require "faraday"
require "json"

module Geolocator
  module Providers
    class Ipstack < Base
      DEFAULT_BASE_URL = "http://api.ipstack.com".freeze

      def initialize(access_key: ENV["IPSTACK_ACCESS_KEY"],
                     base_url: ENV.fetch("IPSTACK_BASE_URL", DEFAULT_BASE_URL),
                     client: nil)
        @access_key = access_key.to_s
        @base_url = base_url
        @client = client || build_client
      end

      def lookup(ip)
        raise ConfigurationError, "IPSTACK_ACCESS_KEY is not configured" if @access_key.empty?

        response = perform_request(ip)
        body = parse(response)
        ensure_success!(ip, response, body)
        normalize(body)
      end

      private

      def build_client
        Faraday.new(url: @base_url) do |conn|
          conn.options.timeout = Integer(ENV.fetch("IPSTACK_TIMEOUT", 5))
          conn.options.open_timeout = Integer(ENV.fetch("IPSTACK_OPEN_TIMEOUT", 5))
          conn.adapter Faraday.default_adapter
        end
      end

      def perform_request(ip)
        @client.get("/#{ip}", access_key: @access_key, output: "json")
      rescue Faraday::Error => e
        raise ProviderError, "ipstack request failed: #{e.message}"
      end

      def parse(response)
        JSON.parse(response.body.to_s)
      rescue JSON::ParserError
        raise ProviderError, "ipstack returned a non-JSON response (HTTP #{response.status})"
      end

      def ensure_success!(ip, response, body)
        raise ProviderError, "ipstack responded with HTTP #{response.status}" unless response.success?
        raise ProviderError, "unexpected ipstack payload" unless body.is_a?(Hash)

        if body["success"] == false
          info = body.dig("error", "info") || body.dig("error", "type") || "unknown error"
          raise ProviderError, "ipstack error: #{info}"
        end

        if body["latitude"].nil? && body["country_code"].nil?
          raise ProviderError, "ipstack returned no geolocation data for #{ip}"
        end
      end

      def normalize(body)
        {
          ip: body["ip"],
          hostname: body["hostname"],
          continent_code: body["continent_code"],
          continent_name: body["continent_name"],
          country_code: body["country_code"],
          country_name: body["country_name"],
          region_code: body["region_code"],
          region_name: body["region_name"],
          city: body["city"],
          zip: body["zip"],
          latitude: body["latitude"],
          longitude: body["longitude"],
          raw_response: body
        }
      end
    end
  end
end
