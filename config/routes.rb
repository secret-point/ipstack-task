Rails.application.routes.draw do
  get "/health", to: "health#show"
  get "/up", to: "health#show"

  namespace :api do
    namespace :v1 do
      resources :geolocations, only: %i[index create]
      get    "geolocations/:id", to: "geolocations#show",    as: :geolocation, constraints: { id: %r{[^/]+} }, format: false
      delete "geolocations/:id", to: "geolocations#destroy", constraints: { id: %r{[^/]+} }, format: false
    end
  end
end
