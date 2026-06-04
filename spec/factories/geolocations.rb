FactoryBot.define do
  factory :geolocation do
    sequence(:query) { |n| "192.0.2.#{n}" }
    ip { query }
    url { nil }
    hostname { nil }
    continent_code { "NA" }
    continent_name { "North America" }
    country_code { "US" }
    country_name { "United States" }
    region_code { "CA" }
    region_name { "California" }
    city { "San Francisco" }
    zip { "94107" }
    latitude { 37.7749 }
    longitude { -122.4194 }
    raw_response { { "ip" => ip, "country_name" => country_name } }

    trait :url do
      sequence(:query) { |n| "https://example-#{n}.com" }
      ip { "93.184.216.34" }
      url { query }
      hostname { "example.com" }
    end
  end
end
