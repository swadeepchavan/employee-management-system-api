module Api
  module V1
    module ErrorHandler
      extend ActiveSupport::Concern

      private
      def render_error(message, status, errors = nil)
        response = { message: message }
        response[:errors] = errors if errors.present?

        render json: response, status: status
      end
    end
  end
end
