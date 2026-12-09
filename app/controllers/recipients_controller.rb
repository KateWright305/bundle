class RecipientsController < ApplicationController
  # The charity profile pages are where pending charities are sent,
  # so they must not redirect them again (that would loop forever).
  skip_before_action :send_charity_to_profile, only: %i[show new create]

  # Admin page: the charities waiting for approval.
  def index
    authorize Recipient
    @recipients = Recipient.where(approved: false).order(:created_at)
  end

  def show
    @recipient = Recipient.find(params[:id])
    authorize @recipient
  end

  def new
    @recipient = Recipient.new
    authorize @recipient
  end

  def create
    @recipient = Recipient.new(recipient_params)
    authorize @recipient
    # The charity profile belongs to the logged-in charity user.
    # approved is not in the params, so it keeps its default: false (pending).
    @recipient.user = current_user

    if @recipient.save
      redirect_to recipient_path(@recipient), notice: "Thank you! Your charity is now waiting for approval."
    else
      render :new, status: :unprocessable_content
    end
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

  def recipient_params
    # category_ids: [] means "a list of category ids", from the checkboxes.
    params.expect(recipient: [:title, :address, :overview, :website_url, { category_ids: [] }])
  end

  # The admin can only change approved. The charity's other information stays the same.
  def approval_params
    params.expect(recipient: [:approved])
  end
end
