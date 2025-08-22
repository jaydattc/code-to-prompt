# Code to Prompt

[![Ruby](https://img.shields.io/badge/ruby-%23CC342D.svg?style=for-the-badge&logo=ruby&logoColor=white)](https://www.ruby-lang.org/)
[![RSpec](https://img.shields.io/badge/tested%20with-rspec-red.svg)](https://rspec.info/)
[![Coverage](https://img.shields.io/badge/coverage-92%25-brightgreen.svg)](https://github.com/simplecov-ruby/simplecov)

A Ruby gem that converts codebases (local directories or GitHub repositories) into formatted text or markdown files, preserving directory structure and file contents. Perfect for sharing code with AI models, creating documentation, or code analysis.

## ✨ Features

- **Multi-source input**: Local directories and GitHub repositories
- **Flexible output**: Text files (.txt) and Markdown files (.md) with syntax highlighting
- **Directory tree visualization**: Automatic generation of folder structure
- **Smart exclusions**: Pattern-based file and directory filtering
- **GitHub integration**: Direct cloning and processing of repositories
- **Comprehensive CLI**: Full command-line interface with verbose logging
- **High test coverage**: 92%+ test coverage with RSpec

## 🚀 Installation

### Install from Source

```bash
git clone https://github.com/yourusername/code-to-prompt.git
cd code-to-prompt
bundle install
gem build code-to-prompt.gemspec
gem install ./code-to-prompt-0.1.0.gem
```

### Install from RubyGems (Coming Soon)

```bash
gem install code-to-prompt
```

## 📖 Usage

### Command Line Interface

#### Basic Usage

```bash
# Convert local directory to text
code-to-prompt --input ./my_project --output output.txt --output_type txt

# Convert to markdown with syntax highlighting
code-to-prompt --input ./my_project --output output.md --output_type md

# Process GitHub repository
code-to-prompt --input https://github.com/user/repo --output repo.md --output_type md
```

#### Advanced Usage with Exclusions

```bash
# Exclude specific patterns
code-to-prompt --input ./my_project --output output.md --output_type md --exclude "*.log,node_modules/,dist/"

# Exclude hidden files
code-to-prompt --input ./my_project --output output.txt --output_type txt --exclude_hidden

# Verbose mode for detailed logging
code-to-prompt --input ./my_project --output output.md --output_type md --verbose

# Multiple exclusion patterns
code-to-prompt --input ./my_project --output output.md --output_type md --exclude "*.pyc" --exclude "build/" --exclude "venv/"
```

### Ruby API

```ruby
require 'code_to_prompt'

# Basic usage
converter = CodeToPrompt::Converter.new(
  input: './my_project',
  output: './output.md',
  output_type: 'md'
)
converter.convert

# Advanced usage with exclusions
converter = CodeToPrompt::Converter.new(
  input: './my_project',
  output: './output.txt',
  output_type: 'txt',
  exclude: ['*.log', 'node_modules/', '*.tmp'],
  exclude_hidden: true,
  verbose: true
)
converter.convert
```

## 🔧 CLI Parameters

| Parameter | Description | Example |
|-----------|-------------|---------|
| `--input` | Input path (local directory or GitHub URL) | `./my_project` or `https://github.com/user/repo` |
| `--output` | Output file path | `./output.md` |
| `--output_type` | Output format (`txt` or `md`) | `md` |
| `--exclude` | Exclude patterns (repeatable) | `--exclude "*.log" --exclude "node_modules/"` |
| `--exclude_hidden` | Exclude hidden files and directories | |
| `--verbose` | Enable detailed logging | |
| `--help` | Show help message | |
| `--version` | Show version | |

## 📁 Output Format

### Text Output (.txt)
```
Directory Structure:
├── README.md
├── lib/
│   ├── code_to_prompt.rb
│   └── code_to_prompt/
│       ├── cli.rb
│       └── converter.rb
└── spec/

File Contents:

--- File: README.md ---
# My Project
...

--- File: lib/code_to_prompt.rb ---
require_relative 'code_to_prompt/version'
...
```

### Markdown Output (.md)
```markdown
# Codebase Structure and Contents

## Directory Structure

```
├── README.md
├── lib/
│   ├── code_to_prompt.rb
│   └── code_to_prompt/
└── spec/
```

## File Contents

### `README.md`

```markdown
# My Project
...
```

### `lib/code_to_prompt.rb`

```ruby
require_relative 'code_to_prompt/version'
...
```
```

## 🎯 Use Cases

- **AI/LLM Integration**: Prepare codebases for language model analysis
- **Code Review**: Generate comprehensive code overviews
- **Documentation**: Create single-file documentation from projects  
- **Code Analysis**: Feed entire codebases to analysis tools
- **Learning**: Study open-source projects more effectively
- **Migration Planning**: Document legacy codebases before migration

## 🧪 Development

### Running Tests

```bash
bundle install
bundle exec rspec
```

### Building the Gem

```bash
gem build code-to-prompt.gemspec
```

### Installing Locally

```bash
gem install ./code-to-prompt-0.1.0.gem
```

## 📊 Test Coverage

The project maintains high test coverage with comprehensive specs:

```bash
bundle exec rspec
# 17 examples, 0 failures
# Coverage: 92.31% (228/247 lines)
```

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Write tests for your changes
4. Ensure all tests pass (`bundle exec rspec`)
5. Commit your changes (`git commit -am 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🔄 Changelog

### v0.1.0 (Current)
- Initial release
- Basic text and markdown output
- Directory tree generation
- GitHub repository support
- Pattern-based exclusions
- CLI interface
- High test coverage (92%+)

## 🙏 Acknowledgments

- Inspired by [codebase-to-text](https://github.com/QaisarRajput/codebase_to_text) Python implementation
- Built with Ruby and love ❤️
- Uses [git gem](https://github.com/ruby-git/ruby-git) for GitHub integration

## 📞 Support

If you encounter any issues or have questions:

1. Check the [Issues](https://github.com/yourusername/code-to-prompt/issues) page
2. Create a new issue with detailed information
3. Include your Ruby version and gem version
4. Provide sample input/output if possible

---

**Made with ❤️ for the Ruby community**
