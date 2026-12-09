class RecipientsController < ApplicationController
  # The charity profile pages are where pending charities are sent,
  # so they must not redirect them again (that would loop forever).
  skip_before_action :send_charity_to_profile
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

  private

  def recipient_params
    # category_ids: [] means "a list of category ids", from the checkboxes.
    params.expect(recipient: [:title, :address, :overview, :website_url, { category_ids: [] }])
  end
end
