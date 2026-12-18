class Api::BaseController < ActionController::API
  before_action :authenticate
  rescue_from ActiveRecord::RecordNotFound do
    render json: { error: "Record not found. Refresh your week." }, status: :not_found
  end

  private
    def authenticate
      # A reverse proxy may reserve Authorization for HTTP Basic.
      token = request.headers["X-Fitly-Token"].presence ||
        request.authorization.to_s[/\ABearer (\S+)\z/, 1]
      Current.session = Session.find_signed(token, purpose: :android) if token
      head :unauthorized unless Current.session
    end
end
