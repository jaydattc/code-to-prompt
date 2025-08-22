# frozen_string_literal: true

require 'optparse'

module CodeToPrompt
  class CLI
    def self.start(argv = ARGV)
      new(argv).run
    end

    def initialize(argv)
      @argv = argv
      @options = {}
    end

    def run
      parse_options
      converter = Converter.new(@options)
      converter.convert
    rescue Error => e
      warn "Error: #{e.message}"
      exit 1
    rescue Interrupt
      warn "\nInterrupted"
      exit 1
    end

    private

    def parse_options
      OptionParser.new do |opts|
        opts.banner = 'Usage: code-to-prompt --input PATH --output FILE --output_type TYPE [options]'

        opts.on('--input INPUT', 'Input path or GitHub URL') { |v| @options[:input] = v }
        opts.on('--output OUTPUT', 'Output file path') { |v| @options[:output] = v }
        opts.on('--output_type TYPE', 'Output type (txt or md)') { |v| @options[:output_type] = v }
        opts.on('--exclude EXCLUDE', Array, 'Exclude patterns (comma-separated, repeatable)') do |v|
          @options[:exclude] ||= []
          @options[:exclude].concat(v)
        end
        opts.on('--exclude_hidden', 'Exclude hidden files') { @options[:exclude_hidden] = true }
        opts.on('--verbose', 'Verbose logging') { @options[:verbose] = true }

        opts.on('-h', '--help', 'Show this help') do
          puts opts
          exit
        end

        opts.on('--version', 'Show version') do
          puts CodeToPrompt::VERSION
          exit
        end
      end.parse!(@argv)
    end
  end
end
