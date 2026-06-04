module IpstackHelpers
  IPSTACK_SUCCESS = {
    "ip" => "8.8.8.8",
    "type" => "ipv4",
    "continent_code" => "NA",
    "continent_name" => "North America",
    "country_code" => "US",
    "country_name" => "United States",
    "region_code" => "OH",
    "region_name" => "Ohio",
    "city" => "Glenmont",
    "zip" => "44628",
    "latitude" => 40.5369,
    "longitude" => -82.1287
  }.freeze

  def stub_ipstack_success(ip, body: IPSTACK_SUCCESS)
    stub_request(:get, "http://api.ipstack.com/#{ip}")
      .with(query: hash_including("access_key" => "test-access-key"))
      .to_return(
        status: 200,
        body: body.merge("ip" => ip).to_json,
        headers: { "Content-Type" => "application/json" }
      )
  end

  def stub_ipstack_error(ip, info: "Your monthly API request volume has been reached.")
    stub_request(:get, "http://api.ipstack.com/#{ip}")
      .with(query: hash_including("access_key" => "test-access-key"))
      .to_return(
        status: 200,
        body: { "success" => false, "error" => { "code" => 104, "type" => "monthly_limit_reached", "info" => info } }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
  end
end

RSpec.configure do |config|
  config.include IpstackHelpers
end
