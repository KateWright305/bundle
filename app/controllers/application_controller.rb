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

  # Devise calls this method to choose the page shown after log in and after sign up.
  # A charity user without a charity profile goes to the profile form first.
  # Everyone else goes where Devise normally sends them (super).
  def after_sign_in_path_for(user)
    if user.role == "charity" && user.recipient.nil?
      new_recipient_path
    else
      super
    end
  end

  def user_not_authorized
    flash[:alert] = "You are not allowed to do this."
    redirect_back_or_to root_path
  end
end
