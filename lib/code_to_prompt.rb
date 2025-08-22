# frozen_string_literal: true

require_relative 'code_to_prompt/version'
require_relative 'code_to_prompt/converter'
require_relative 'code_to_prompt/cli'

module CodeToPrompt
  class Error < StandardError; end
end
