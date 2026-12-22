module Authorization
  extend ActiveSupport::Concern

  private

  def authorize_role(*roles)
    return if roles.include?(current_user.role)

    forbidden
  end

  def forbidden
    render json: { error: "Forbidden" }, status: :forbidden
  end
end
