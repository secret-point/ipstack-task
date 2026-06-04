module Geolocator
  module Providers
    class Base
      ATTRIBUTES = %i[
        ip hostname
        continent_code continent_name
        country_code country_name
        region_code region_name
        city zip
        latitude longitude
        raw_response
      ].freeze

      def lookup(_ip)
        raise NotImplementedError, "#{self.class}#lookup(ip) must be implemented"
      end
    end
  end
end
