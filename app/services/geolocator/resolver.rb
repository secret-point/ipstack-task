module Geolocator
  class Resolver
    def initialize(provider: Geolocator.provider)
      @provider = provider
    end

    def call(raw_query)
      classified = QueryClassifier.call(raw_query)
      geo = @provider.lookup(classified[:ip])

      geo.merge(
        query: classified[:query],
        url: classified[:url],
        ip: geo[:ip].presence || classified[:ip],
        hostname: geo[:hostname].presence || classified[:hostname]
      )
    end
  end
end
