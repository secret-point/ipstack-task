module Api
  module V1
    class BaseController < ApplicationController
      before_action :authenticate_request!

      rescue_from Geolocator::InvalidQuery,           with: :render_invalid_query
      rescue_from Geolocator::UnresolvableHost,       with: :render_invalid_query
      rescue_from Geolocator::ProviderError,          with: :render_provider_error
      rescue_from Geolocator::ConfigurationError,     with: :render_service_unavailable
      rescue_from ActiveRecord::RecordNotFound,       with: :render_not_found
      rescue_from ActiveRecord::RecordInvalid,        with: :render_record_invalid
      rescue_from ActionController::ParameterMissing, with: :render_bad_request

      private

      def authenticate_request!
        return unless Rails.configuration.x.api.require_authentication
        return if valid_token?(presented_token)

        render_error(
          status: :unauthorized,
          title: "Unauthorized",
          detail: "A valid API key is required. Provide it via the 'Authorization: Bearer <key>' or 'X-Api-Key' header."
        )
      end

      def presented_token
        authorization = request.headers["Authorization"].to_s
        if authorization.match?(/\ABearer /i)
          authorization.split(" ", 2).last.to_s
        else
          request.headers["X-Api-Key"].to_s
        end
      end

      def valid_token?(token)
        return false if token.empty?

        Rails.configuration.x.api.tokens.any? do |key|
          ActiveSupport::SecurityUtils.secure_compare(key, token)
        end
      end

      def render_collection(records)
        render json: GeolocationSerializer.new(records).serializable_hash
      end

      def render_resource(record, status: :ok)
        render json: GeolocationSerializer.new(record).serializable_hash, status: status
      end

      def render_error(status:, title:, detail:, meta: nil)
        error = { status: Rack::Utils.status_code(status).to_s, title: title, detail: detail }
        error[:meta] = meta if meta
        render json: { errors: [error] }, status: status
      end

      def render_invalid_query(exception)
        render_error(status: :unprocessable_entity, title: "Invalid query", detail: exception.message)
      end

      def render_provider_error(exception)
        render_error(status: :bad_gateway, title: "Geolocation provider error", detail: exception.message)
      end

      def render_service_unavailable(exception)
        render_error(status: :service_unavailable, title: "Service unavailable", detail: exception.message)
      end

      def render_not_found(exception)
        render_error(status: :not_found, title: "Not found", detail: exception.message)
      end

      def render_bad_request(exception)
        render_error(status: :bad_request, title: "Bad request", detail: exception.message)
      end

      def render_record_invalid(exception)
        render json: { errors: serialize_model_errors(exception.record) }, status: :unprocessable_entity
      end

      def serialize_model_errors(record)
        record.errors.map do |error|
          {
            status: "422",
            title: "Validation failed",
            detail: error.full_message,
            source: { pointer: "/data/attributes/#{error.attribute}" }
          }
        end
      end
    end
  end
end
