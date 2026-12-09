class RecipientsController < ApplicationController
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
      redirect_to root_path, notice: "Thank you! Your charity is now waiting for approval."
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
