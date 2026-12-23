module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_user
  end

  private

  attr_reader :current_user

  def authenticate_user
    header = request.authorization.to_s
    scheme, token, extra = header.split(" ")

    unless scheme&.casecmp?("Bearer") && token.present? && extra.nil?
      return unauthorized
    end

    payload = JsonWebToken.decode(token)

    return unauthorized unless payload

    @current_user = Employee.find_by(id: payload["sub"])

    return unauthorized unless @current_user

    unless @current_user.employment_status == "active"
      render json: {
        error: "Your account is inactive"
      }, status: :forbidden
    end
  end

  def unauthorized
    response.set_header("WWW-Authenticate", "Bearer")
    render json: { error: "Unauthorized" }, status: :unauthorized
  end
end
