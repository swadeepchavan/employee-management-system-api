class JsonWebToken
  ALGORITHM = "HS256"

  def self.encode(user_id, exp = 1.hour.from_now)
    payload = {
      sub: user_id.to_s,
      exp: exp.to_i
    }

    JWT.encode(payload, secret_key, ALGORITHM)
  end

  def self.decode(token)
    decoded = JWT.decode(token, secret_key, true, { algorithm: ALGORITHM, required_claims: %w[sub exp] })
    decoded.first
  rescue JWT::DecodeError
    nil
  end

  def self.secret_key
    Rails.application.credentials.dig(:jwt, :secret_key).presence ||
      ENV["JWT_SECRET_KEY"].presence ||
      raise("JWT secret key is missing")
  end

  private_class_method :secret_key
end
