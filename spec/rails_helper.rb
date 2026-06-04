require "spec_helper"

ENV["RAILS_ENV"] ||= "test"
ENV["IPSTACK_ACCESS_KEY"] = "test-access-key" if ENV["IPSTACK_ACCESS_KEY"].to_s.empty?

require_relative "../config/environment"

abort("The Rails environment is running in production mode!") if Rails.env.production?

require "rspec/rails"
require "webmock/rspec"
require "factory_bot"
require "shoulda/matchers"

WebMock.disable_net_connect!(allow_localhost: true)

Dir[Rails.root.join("spec/support/**/*.rb")].sort.each { |file| require file }

RSpec.configure do |config|
  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!

  config.include FactoryBot::Syntax::Methods
  config.include ApiHelpers, type: :request

  config.before(:suite) do
    Geolocation.delete_all
  end

  config.before do
    Rails.application.config.x.api.tokens = ["test-api-key"]
    Rails.application.config.x.api.require_authentication = true
  end
end

Shoulda::Matchers.configure do |config|
  config.integrate do |with|
    with.test_framework :rspec
    with.library :rails
  end
end
