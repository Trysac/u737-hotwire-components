# frozen_string_literal: true

require "simplecov"
SimpleCov.start do
  skip "/spec/"
  skip "/vendor/"
end

require_relative "support/library_app"
require_relative "support/html"

RSpec.configure do |config|
  config.disable_monkey_patching!
  config.warnings = true
  config.order = :random
  Kernel.srand config.seed

  config.include Html
  config.include Rack::Test::Methods, type: :request
  config.include(Module.new { def app = LibraryApp }, type: :request)
end
