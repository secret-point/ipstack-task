source "https://rubygems.org"

ruby "3.2.3"

gem "rails", "~> 7.1.3"
gem "pg", "~> 1.5"
gem "puma", ">= 6.4"
gem "jsonapi-serializer", "~> 2.2"
gem "faraday", "~> 2.9"
gem "rack-cors", "~> 2.0"
gem "bootsnap", ">= 1.18", require: false

group :development, :test do
  gem "rspec-rails", "~> 6.1"
  gem "factory_bot_rails", "~> 6.4"
  gem "dotenv-rails", "~> 3.1"
end

group :test do
  gem "webmock", "~> 3.23"
  gem "shoulda-matchers", "~> 6.2"
  gem "simplecov", "~> 0.22", require: false
end
