module Api
  module V1
    module ErrorHandler
      extend ActiveSupport::Concern

      included do
      rescue_from ActiveRecord::InvalidForeignKey,
                  with: :handle_invalid_foreign_key
      end

      private
      def render_error(message, status, errors = nil)
        response = { message: message }
        response[:errors] = errors if errors.present?

        render json: response, status: status
      end

      def handle_invalid_foreign_key
        render_error(
          "Invalid reference provided",
          :unprocessable_entity
        )
      end
    end
  end
end
