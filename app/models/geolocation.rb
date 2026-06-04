class Geolocation < ApplicationRecord
  validates :query, presence: true, uniqueness: { case_sensitive: false }
  validates :ip, presence: true

  scope :by_country, ->(code) { where(country_code: code) if code.present? }
  scope :by_city, ->(city) { where("LOWER(city) = ?", city.downcase) if city.present? }

  def self.locate(value)
    value = value.to_s.strip
    return none if value.empty?

    where(query: value).or(where(ip: value)).or(where(url: value))
  end

  def self.locate!(value)
    locate(value).first || raise(ActiveRecord::RecordNotFound, "no geolocation found for #{value.inspect}")
  end
end
