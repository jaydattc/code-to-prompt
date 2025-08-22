# frozen_string_literal: true

require 'spec_helper'

RSpec.describe CodeToPrompt::CLI do
  let(:temp_dir) { Dir.mktmpdir('code-to-prompt-cli-test-') }
  let(:output_file) { File.join(temp_dir, 'output.txt') }

  after { FileUtils.rm_rf(temp_dir) }

  before do
    File.write(File.join(temp_dir, 'test.rb'), "puts 'Hello World'")
  end

  describe '.start' do
    it 'processes valid arguments' do
      argv = [
        '--input', temp_dir,
        '--output', output_file,
        '--output_type', 'txt'
      ]

      expect { described_class.start(argv) }.not_to raise_error
      expect(File).to exist(output_file)
    end

    it 'handles help flag' do
      expect { described_class.start(['--help']) }.to raise_error(SystemExit)
    end

    it 'handles version flag' do
      expect { described_class.start(['--version']) }.to raise_error(SystemExit)
    end

    it 'handles missing required arguments' do
      expect { described_class.start([]) }.to raise_error(SystemExit)
    end
  end
end
