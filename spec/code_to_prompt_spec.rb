# frozen_string_literal: true

require 'spec_helper'

RSpec.describe CodeToPrompt do
  it 'has a version number' do
    expect(CodeToPrompt::VERSION).not_to be nil
  end

  it 'defines Error class' do
    expect(CodeToPrompt::Error).to be < StandardError
  end
end
