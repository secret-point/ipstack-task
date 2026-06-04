module Api
  module V1
    class GeolocationsController < BaseController
      def index
        base = filter_params[:query].present? ? Geolocation.locate(filter_params[:query]) : Geolocation.all

        records = base
                  .by_country(filter_params[:country_code])
                  .by_city(filter_params[:city])
                  .order(created_at: :desc)

        render_collection(records)
      end

      def show
        render_resource(Geolocation.locate!(params[:id]))
      end

      def create
        attributes = Geolocator::Resolver.new.call(create_query)
        record = Geolocation.find_or_initialize_by(query: attributes[:query])
        newly_created = record.new_record?

        record.assign_attributes(attributes)
        record.save!

        render_resource(record, status: newly_created ? :created : :ok)
      rescue ActiveRecord::RecordNotUnique
        render_resource(Geolocation.find_by!(query: attributes[:query]))
      end

      def destroy
        Geolocation.locate!(params[:id]).destroy!
        head :no_content
      end

      private

      def create_query
        params.dig(:data, :attributes, :query) || params[:query]
      end

      def filter_params
        params.fetch(:filter, ActionController::Parameters.new).permit(:query, :country_code, :city)
      end
    end
  end
end
