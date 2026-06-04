samples = [
  {
    query: "8.8.8.8",
    ip: "8.8.8.8",
    url: nil,
    hostname: nil,
    continent_code: "NA",
    continent_name: "North America",
    country_code: "US",
    country_name: "United States",
    region_code: "OH",
    region_name: "Ohio",
    city: "Glenmont",
    zip: "44628",
    latitude: 40.5369,
    longitude: -82.1287,
    raw_response: { "ip" => "8.8.8.8", "type" => "ipv4", "country_name" => "United States" }
  },
  {
    query: "1.1.1.1",
    ip: "1.1.1.1",
    url: nil,
    hostname: "one.one.one.one",
    continent_code: "OC",
    continent_name: "Oceania",
    country_code: "AU",
    country_name: "Australia",
    region_code: "QLD",
    region_name: "Queensland",
    city: "Brisbane",
    zip: "4000",
    latitude: -27.4679,
    longitude: 153.0281,
    raw_response: { "ip" => "1.1.1.1", "type" => "ipv4", "country_name" => "Australia" }
  },
  {
    query: "https://github.com",
    ip: "140.82.121.3",
    url: "https://github.com",
    hostname: "github.com",
    continent_code: "NA",
    continent_name: "North America",
    country_code: "US",
    country_name: "United States",
    region_code: "CA",
    region_name: "California",
    city: "San Francisco",
    zip: "94107",
    latitude: 37.7749,
    longitude: -122.4194,
    raw_response: { "ip" => "140.82.121.3", "type" => "ipv4", "country_name" => "United States" }
  }
]

samples.each do |attributes|
  record = Geolocation.find_or_initialize_by(query: attributes[:query])
  record.update!(attributes)
end

puts "Seeded #{Geolocation.count} geolocation records."
