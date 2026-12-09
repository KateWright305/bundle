class ApplicationController < ActionController::Base
  # Pundit adds the authorize method, used in controllers to check permissions.
  include Pundit::Authorization

  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :send_charity_to_profile, unless: :devise_controller?

  # Handle Pundit authorization errors
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def configure_permitted_parameters
    # :role is permitted at sign up only, so a user cannot change their role later.
    # recipient_attributes: the charity fields of the sign up form (same list as in RecipientsController).
    # approved is not in the list, so a new charity is always pending.
    charity_fields = [:title, :address, :overview, :website_url, { category_ids: [] }]
    devise_parameter_sanitizer.permit(:sign_up, keys: [:first_name, :role, { recipient_attributes: charity_fields }])
    devise_parameter_sanitizer.permit(:account_update, keys: [:first_name])
  end

  # Runs before every page, except the Devise pages (log in, log out, sign up, edit account).
  # A charity user only gets access to the app once an admin has approved it.
  # Until then, they are sent to the profile form or to their profile page.
  def send_charity_to_profile
    return unless user_signed_in? && current_user.role == "charity"

    if current_user.recipient.nil?
      redirect_to new_recipient_path
    elsif !current_user.recipient.approved
      redirect_to recipient_path(current_user.recipient)
    end
  end

  def user_not_authorized
    flash[:alert] = "You are not allowed to do this."
    redirect_back_or_to root_path
  end
end
