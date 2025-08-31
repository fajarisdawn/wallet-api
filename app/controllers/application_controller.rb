class ApplicationController < ActionController::API
  before_action :authorize_request

  def not_found
    render json: { error: "not_found" }
  end

  def renderResponse(code, message, response_status, status, data)
    render json: {
      message: message,
      code: code,
      status: response_status,
      data: data
    }, status: status
  end

  private

  def authorize_request
    header = request.headers["Authorization"]
    header = header.split(" ").last if header
    decoded = JsonWebToken.decode(header)
    @current_user = User.find(decoded[:user_id]) if decoded
    rescue ActiveRecord::RecordNotFound, JWT::DecodeError
      renderResponse(401, "Unauthorized access", false, :unauthorized, nil)
  end
end
