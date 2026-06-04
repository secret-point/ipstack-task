module ApiHelpers
  def json_headers
    { "Content-Type" => "application/json", "Accept" => "application/json" }
  end

  def auth_headers(token = "test-api-key")
    json_headers.merge("Authorization" => "Bearer #{token}")
  end

  def json_body
    JSON.parse(response.body)
  end
end
