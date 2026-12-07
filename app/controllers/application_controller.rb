class ApplicationController < ActionController::Base
  # Pundit adds the authorize method, used in controllers to check permissions.
  include Pundit::Authorization

  before_action :authenticate_user!

  # When a policy says no, Pundit raises Pundit::NotAuthorizedError.
  # Instead of showing an error page, we send the user back with a message.
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def user_not_authorized
    flash[:alert] = "You are not allowed to do this."
    redirect_back_or_to root_path
  end
end
