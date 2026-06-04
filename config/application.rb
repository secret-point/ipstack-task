require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_record/railtie"
require "action_controller/railtie"

Bundler.require(*Rails.groups)

module IpstackApi
  class Application < Rails::Application
    config.load_defaults 7.1

    config.api_only = true

    config.generators do |g|
      g.test_framework :rspec
      g.orm :active_record, primary_key_type: :bigint
    end
  end
end
