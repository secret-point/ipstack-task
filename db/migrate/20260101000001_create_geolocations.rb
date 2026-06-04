class CreateGeolocations < ActiveRecord::Migration[7.1]
  def change
    create_table :geolocations do |t|
      t.string :query, null: false
      t.string :ip
      t.string :url
      t.string :hostname
      t.string :continent_code
      t.string :continent_name
      t.string :country_code
      t.string :country_name
      t.string :region_code
      t.string :region_name
      t.string :city
      t.string :zip
      t.decimal :latitude, precision: 10, scale: 6
      t.decimal :longitude, precision: 10, scale: 6
      t.jsonb :raw_response, null: false, default: {}

      t.timestamps
    end

    add_index :geolocations, :query, unique: true
    add_index :geolocations, :ip
    add_index :geolocations, :country_code
  end
end
