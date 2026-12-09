class ApplicationController < ActionController::Base
  # Pundit adds the authorize method, used in controllers to check permissions.
  include Pundit::Authorization

  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  # Handle Pundit authorization errors
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def configure_permitted_parameters
    # :role is permitted at sign up only, so a user cannot change their role later.
    devise_parameter_sanitizer.permit(:sign_up, keys: %i[first_name role])
    devise_parameter_sanitizer.permit(:account_update, keys: [:first_name])
  end

  def user_not_authorized
    flash[:alert] = "You are not allowed to do this."
    redirect_back_or_to root_path
  end
end
