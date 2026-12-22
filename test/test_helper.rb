ENV["RAILS_ENV"] ||= "test"
require "securerandom"
ENV["JWT_SECRET_KEY"] ||= SecureRandom.hex(32)
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Add more helper methods to be used by all tests here...
  end
end
