class RecipientsController < ApplicationController
  # The profile page is where pending charities are sent,
  # so it must not redirect them again (that would loop forever).
  skip_before_action :send_charity_to_profile, only: [:show]

  # Admin page: the charities waiting for approval.
  def index
    authorize Recipient
    @recipients = Recipient.where(approved: false).order(:created_at)
  end

  def show
    @recipient = Recipient.find(params[:id])
    authorize @recipient
  end

  # Used by the "Approve" button on the admin page.
  def update
    @recipient = Recipient.find(params[:id])
    authorize @recipient

    if @recipient.update(approval_params)
      redirect_to recipients_path, notice: "#{@recipient.title} is approved."
    else
      # There is no edit page to show the errors on, so we go back to the list.
      redirect_to recipients_path, alert: "#{@recipient.title} could not be approved."
    end
  end

  private

  # The admin can only change approved. The charity's other information stays the same.
  def approval_params
    params.expect(recipient: [:approved])
  end
end
