# frozen_string_literal: true

require 'spec_helper'

RSpec.describe CodeToPrompt::Converter do
  let(:temp_dir) { Dir.mktmpdir('code-to-prompt-test-') }
  let(:output_file) { File.join(temp_dir, 'output.txt') }

  after { FileUtils.rm_rf(temp_dir) }

  describe '#initialize' do
    context 'with valid options' do
      let(:options) do
        {
          input: temp_dir,
          output: output_file,
          output_type: 'txt'
        }
      end

      it 'initializes successfully' do
        expect { described_class.new(options) }.not_to raise_error
      end
    end

    context 'with invalid output_type' do
      let(:options) do
        {
          input: temp_dir,
          output: output_file,
          output_type: 'invalid'
        }
      end

      it 'raises an error' do
        expect { described_class.new(options) }.to raise_error(CodeToPrompt::Error, /Invalid output_type/)
      end
    end

    context 'without input' do
      let(:options) { { output: output_file } }

      it 'raises an error' do
        expect { described_class.new(options) }.to raise_error(CodeToPrompt::Error, /Input path required/)
      end
    end

    context 'without output' do
      let(:options) { { input: temp_dir } }

      it 'raises an error' do
        expect { described_class.new(options) }.to raise_error(CodeToPrompt::Error, /Output path required/)
      end
    end
  end

  describe '#convert' do
    let(:converter) do
      described_class.new(
        input: temp_dir,
        output: output_file,
        output_type: 'txt'
      )
    end

    before do
      # Create test files
      File.write(File.join(temp_dir, 'test.rb'), "puts 'Hello World'")
      File.write(File.join(temp_dir, 'README.md'), '# Test Project')
      Dir.mkdir(File.join(temp_dir, 'subdir'))
      File.write(File.join(temp_dir, 'subdir', 'nested.py'), 'print("Nested file")')
    end

    it 'creates output file' do
      converter.convert
      expect(File).to exist(output_file)
    end

    it 'includes directory structure' do
      converter.convert
      content = File.read(output_file)
      expect(content).to include('Directory Structure:')
    end

    it 'includes file contents' do
      converter.convert
      content = File.read(output_file)
      expect(content).to include('File Contents:')
      expect(content).to include("puts 'Hello World'")
      expect(content).to include('# Test Project')
      expect(content).to include('print("Nested file")')
    end

    context 'with markdown output' do
      let(:converter) do
        described_class.new(
          input: temp_dir,
          output: output_file.sub('.txt', '.md'),
          output_type: 'md'
        )
      end

      it 'creates markdown formatted output' do
        converter.convert
        content = File.read(output_file.sub('.txt', '.md'))
        expect(content).to include('# Codebase Structure and Contents')
        expect(content).to include('## Directory Structure')
        expect(content).to include('## File Contents')
        expect(content).to include('```ruby')
        expect(content).to include('```python')
      end
    end

    context 'with exclusions' do
      let(:converter) do
        described_class.new(
          input: temp_dir,
          output: output_file,
          output_type: 'txt',
          exclude: ['*.py']
        )
      end

      it 'excludes specified patterns' do
        converter.convert
        content = File.read(output_file)
        expect(content).not_to include('print("Nested file")')
        expect(content).to include("puts 'Hello World'")
      end
    end

    context 'with hidden file exclusion' do
      let(:converter) do
        described_class.new(
          input: temp_dir,
          output: output_file,
          output_type: 'txt',
          exclude_hidden: true
        )
      end

      before do
        File.write(File.join(temp_dir, '.hidden'), 'secret content')
      end

      it 'excludes hidden files' do
        converter.convert
        content = File.read(output_file)
        expect(content).not_to include('secret content')
      end
    end
  end

  describe '#language_for_extension' do
    let(:converter) do
      described_class.new(
        input: temp_dir,
        output: output_file,
        output_type: 'md'
      )
    end

    it 'maps extensions correctly' do
      expect(converter.send(:language_for_extension, 'rb')).to eq('ruby')
      expect(converter.send(:language_for_extension, 'py')).to eq('python')
      expect(converter.send(:language_for_extension, 'js')).to eq('javascript')
      expect(converter.send(:language_for_extension, 'unknown')).to eq('text')
    end
  end
end
