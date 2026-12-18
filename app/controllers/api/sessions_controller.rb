class Api::SessionsController < Api::BaseController
  include ActionController::RateLimiting
  skip_before_action :authenticate, only: :create
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { head :too_many_requests }

  def create
    return head :unauthorized if params[:email_address].blank? || params[:password].blank?

    user = User.authenticate_by(params.permit(:email_address, :password))
    return head :unauthorized unless user

    session = user.sessions.create!(user_agent: request.user_agent, ip_address: request.remote_ip)
    render json: { token: session.signed_id(purpose: :android, expires_in: 30.days) }, status: :created
  end

  def destroy
    Current.session.destroy!
    head :no_content
  end
end
