# frozen_string_literal: true

require 'fileutils'
require 'tmpdir'
require 'git'

module CodeToPrompt
  class Converter
    attr_reader :input, :output, :output_type, :exclude, :exclude_hidden, :verbose

    def initialize(options = {})
      @input = options[:input]
      @output = options[:output]
      @output_type = options[:output_type] || 'txt'
      @exclude = Array(options[:exclude])
      @exclude_hidden = options[:exclude_hidden] || false
      @verbose = options[:verbose] || false
      validate_options
    end

    def convert
      dir = prepare_input
      tree = build_tree(dir)
      content = build_content(dir)
      write_output(content, tree)
      dir
    ensure
      cleanup(dir) if dir != input && dir
    end

    private

    def validate_options
      raise Error, "Invalid output_type. Must be 'txt' or 'md'." unless %w[txt md].include?(output_type)
      raise Error, 'Input path required.' if input.nil? || input.empty?
      raise Error, 'Output path required.' if output.nil? || output.empty?
    end

    def prepare_input
      if github_url?(input)
        log("Cloning GitHub repo: #{input}")
        temp_dir = Dir.mktmpdir('code-to-prompt-')
        Git.clone(input, temp_dir)
        temp_dir
      else
        log("Using local directory: #{input}")
        raise Error, "Directory does not exist: #{input}" unless File.directory?(input)
        input
      end
    end

    def github_url?(url)
      url.start_with?('http') && url.include?('github.com')
    end

    def build_tree(dir)
      log('Building directory tree...')

      if system('which tree > /dev/null 2>&1')
        build_tree_with_command(dir)
      else
        log('Tree command not available, building tree manually...')
        build_tree_manually(dir, dir)
      end
    end

    def build_tree_with_command(dir)
      exclude_args = exclude.map { |e| "-I '#{e}'" }.join(' ')
      hidden_arg = exclude_hidden ? '-I ".*"' : ''
      tree_cmd = "tree -a --noreport #{hidden_arg} #{exclude_args}"

      Dir.chdir(dir) do
        tree_output = `#{tree_cmd} 2>/dev/null`
        return tree_output unless tree_output.empty?
      end

      build_tree_manually(dir, dir)
    end

    def build_tree_manually(dir, root_dir, prefix = '')
      return '' if should_exclude_path(dir, root_dir)

      tree = ''
      entries = filtered_entries(dir)

      entries.each_with_index do |entry, index|
        path = File.join(dir, entry)
        is_last_entry = (index == entries.length - 1)
        current_prefix = is_last_entry ? '└── ' : '├── '
        tree += "#{prefix}#{current_prefix}#{entry}\n"

        if File.directory?(path)
          extension = is_last_entry ? '    ' : '│   '
          tree += build_tree_manually(path, root_dir, prefix + extension)
        end
      end

      tree
    end

    def filtered_entries(dir)
      entries = Dir.entries(dir).reject { |e| e == '.' || e == '..' }
      entries = entries.reject { |e| exclude_hidden && e.start_with?('.') }
      entries = entries.reject { |e| should_exclude_pattern(e) }
      entries.sort
    end

    def should_exclude_path(path, root_dir)
      relative_path = path.sub("#{root_dir}/", '')
      exclude.any? { |pattern| File.fnmatch?(pattern, relative_path, File::FNM_PATHNAME) }
    end

    def should_exclude_pattern(filename)
      exclude.any? { |pattern| File.fnmatch?(pattern, filename) }
    end

    def should_exclude_file(relative_path, filename)
      exclude.any? do |pattern|
        # Direct filename match
        return true if File.fnmatch?(pattern, filename, File::FNM_PATHNAME)
        
        # Direct relative path match
        return true if File.fnmatch?(pattern, relative_path, File::FNM_PATHNAME)
        
        # Directory pattern matching (e.g., "spec/*" should match "spec/file.rb")
        if pattern.include?('/')
          # Handle patterns like "spec/*" - should match any file in spec directory
          if pattern.end_with?('/*')
            dir_pattern = pattern.chomp('/*')
            return true if relative_path.start_with?("#{dir_pattern}/")
          end
          
          # Handle patterns like "spec/" - should match any file in spec directory
          if pattern.end_with?('/')
            dir_pattern = pattern.chomp('/')
            return true if relative_path.start_with?("#{dir_pattern}/")
          end
          
          # Handle recursive patterns like "**/spec/**"
          if pattern.include?('**')
            return true if File.fnmatch?(pattern, relative_path, File::FNM_PATHNAME)
          end
        end
        
        false
      end
    end

    def build_content(dir)
      files_content = []

      Dir.glob("#{dir}/**/*", File::FNM_DOTMATCH).each do |file|
        next if File.directory?(file)

        relative_path = file.sub("#{dir}/", '')
        next if exclude_hidden && File.basename(file).start_with?('.')
        next if should_exclude_file(relative_path, File.basename(file))

        log("Including file: #{relative_path}")

        begin
          file_content = File.read(file)
          files_content << {
            path: relative_path,
            content: file_content,
            extension: File.extname(file).downcase.gsub('.', '')
          }
        rescue => e
          files_content << {
            path: relative_path,
            content: "Error reading file: #{e.message}",
            extension: 'text'
          }
        end
      end

      files_content.sort_by { |f| f[:path] }
    end

    def write_output(files_content, tree)
      log("Writing to #{output} (type: #{output_type})")

      if output_type == 'txt'
        write_txt_output(files_content, tree)
      else
        write_markdown_output(files_content, tree)
      end

      log("Conversion complete. Output saved to #{output}")
    end

    def write_txt_output(files_content, tree)
      content = "Directory Structure:\n#{tree}\n\nFile Contents:\n"

      files_content.each do |file|
        content += "\n--- File: #{file[:path]} ---\n"
        content += file[:content]
        content += "\n"
      end

      File.write(output, content)
    end

    def write_markdown_output(files_content, tree)
      content = "# Codebase Structure and Contents\n\n"
      content += "## Directory Structure\n\n"
      content += "```\n#{tree}\n```\n\n"
      content += "## File Contents\n\n"

      files_content.each do |file|
        content += "### `#{file[:path]}`\n\n"
        language = language_for_extension(file[:extension])
        content += "```#{language}\n"
        content += file[:content]
        content += "\n```\n\n"
      end

      File.write(output, content)
    end

    def language_for_extension(ext)
      language_map = {
        'rb' => 'ruby', 'py' => 'python', 'js' => 'javascript', 'ts' => 'typescript',
        'java' => 'java', 'c' => 'c', 'cpp' => 'cpp', 'cc' => 'cpp', 'cxx' => 'cpp',
        'h' => 'c', 'hpp' => 'cpp', 'cs' => 'csharp', 'php' => 'php', 'go' => 'go',
        'rs' => 'rust', 'swift' => 'swift', 'kt' => 'kotlin', 'scala' => 'scala',
        'sh' => 'bash', 'bash' => 'bash', 'zsh' => 'bash', 'fish' => 'bash',
        'ps1' => 'powershell', 'html' => 'html', 'htm' => 'html', 'xml' => 'xml',
        'css' => 'css', 'scss' => 'scss', 'sass' => 'sass', 'less' => 'less',
        'json' => 'json', 'yaml' => 'yaml', 'yml' => 'yaml', 'toml' => 'toml',
        'ini' => 'ini', 'cfg' => 'ini', 'conf' => 'ini', 'sql' => 'sql',
        'md' => 'markdown', 'markdown' => 'markdown', 'txt' => 'text', 'log' => 'text',
        'dockerfile' => 'dockerfile', 'makefile' => 'makefile', 'r' => 'r',
        'matlab' => 'matlab', 'm' => 'matlab'
      }

      language_map[ext] || 'text'
    end

    def cleanup(dir)
      FileUtils.rm_rf(dir)
      log('Cleaned up temporary directory.')
    end

    def log(message)
      puts "[VERBOSE] #{message}" if verbose
    end
  end
end
