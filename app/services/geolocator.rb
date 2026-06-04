module Geolocator
  class Error < StandardError; end

  class InvalidQuery < Error; end

  class UnresolvableHost < Error; end

  class ProviderError < Error; end

  class ConfigurationError < Error; end

  PROVIDERS = {
    "ipstack" => "Geolocator::Providers::Ipstack"
  }.freeze

  module_function

  def provider
    provider_class.new
  end

  def provider_class
    name = ENV.fetch("GEOLOCATION_PROVIDER", "ipstack").to_s.downcase
    class_name = PROVIDERS[name] or
      raise ConfigurationError, "unknown geolocation provider: #{name.inspect}"

    class_name.constantize
  end
end
