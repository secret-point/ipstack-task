Rails.application.configure do
  configured_keys = ENV.fetch("API_KEY", "").split(",").map(&:strip).reject(&:empty?)
  require_flag = ActiveModel::Type::Boolean.new.cast(ENV.fetch("REQUIRE_API_KEY", "true"))

  config.x.api = ActiveSupport::OrderedOptions.new
  config.x.api.tokens = configured_keys
  config.x.api.require_authentication = require_flag && configured_keys.any?
end
