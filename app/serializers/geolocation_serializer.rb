class GeolocationSerializer
  include JSONAPI::Serializer

  set_type :geolocations
  set_id :id

  attributes :query, :ip, :url, :hostname,
             :continent_code, :continent_name,
             :country_code, :country_name,
             :region_code, :region_name,
             :city, :zip,
             :created_at, :updated_at

  attribute(:latitude) { |record| record.latitude&.to_f }
  attribute(:longitude) { |record| record.longitude&.to_f }
end
