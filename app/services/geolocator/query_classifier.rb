require "ipaddr"
require "resolv"
require "uri"

module Geolocator
  class QueryClassifier
    SCHEME_PATTERN = %r{\A[a-z][a-z0-9+\-.]*://}i

    def self.call(raw)
      new(raw).call
    end

    def initialize(raw)
      @raw = raw.to_s.strip
    end

    def call
      raise InvalidQuery, "query can't be blank" if @raw.empty?

      if ip_address?(@raw)
        { query: @raw, ip: @raw, url: nil, hostname: nil }
      else
        classify_as_url
      end
    end

    private

    def classify_as_url
      host = extract_host(@raw)
      if host.nil? || host.empty?
        raise InvalidQuery, "#{@raw.inspect} is not a valid IP address or URL"
      end

      { query: @raw, ip: resolve(host), url: @raw, hostname: host }
    end

    def ip_address?(value)
      IPAddr.new(value)
      true
    rescue IPAddr::Error
      false
    end

    def extract_host(value)
      candidate = value.match?(SCHEME_PATTERN) ? value : "http://#{value}"
      URI.parse(candidate).host
    rescue URI::InvalidURIError
      nil
    end

    def resolve(host)
      return host if ip_address?(host)

      Resolv.getaddress(host)
    rescue Resolv::ResolvError
      raise UnresolvableHost, "could not resolve host #{host.inspect}"
    end
  end
end
