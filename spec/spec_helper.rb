# frozen_string_literal: true

require "kobana/client"
require "bundler/setup"
require "webmock/rspec"
require "simplecov"

Dir[File.expand_path("support/**/*.rb", __dir__)].each { |f| require f }

SimpleCov.start do
  add_filter "/spec/"
  add_filter "/vendor/"
  minimum_coverage 95
  minimum_coverage_by_file 90
end

RSpec.configure do |config|
  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
    c.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.filter_run_when_matching :focus
  config.example_status_persistence_file_path = ".rspec_status"
  config.warnings = true
  config.default_formatter = "doc" if config.files_to_run.one?
  config.order = :random
  Kernel.srand config.seed

  config.before do
    WebMock.disable_net_connect!(allow_localhost: true)
  end
end
