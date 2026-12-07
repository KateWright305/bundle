class ItemsController < ApplicationController
  before_action :set_item, only: %i[ show edit update destroy ]

  # GET /items : the Donate page (form + "Your items")
  def index
    @item = Item.new
    # Items not given away yet: no donation, or a pending donation
    # (no pickup and not a drop-off yet).
    @items = current_user.items.where(donation_id: [nil] + current_user.pending_donation_ids)
    # true if the user has opened the Match page and has not changed their items since
    @items_submitted = session[:items_submitted]
    # true if the user has clicked "Arrange a collection" and has not changed their items since
    @has_pending_donations = current_user.pending_donation_ids.any?
  end

  # GET /items/1
  def show
  end

  # GET /items/new
  def new
    @item = Item.new
  end

  # GET /items/1/edit
  def edit
  end

  # POST /items
  def create
    @item = Item.new(item_params)
    @item.user = current_user

    if @item.save
      # The items changed, so the user must click "Submit items" again,
      # and the old pending donations no longer match the items.
      session.delete(:items_submitted)
      current_user.clear_pending_donations

      # TODO: Move item analysis into a background job.
      # Replace the synchronous service call with:
      # ItemAnalysisJob.perform_later(@item.id)
      if ItemAnalysisService.new(@item).call
        redirect_to items_path, notice: "Item added."
      else
        redirect_to items_path, alert: "Item added, but we couldn't analyse the photo."
      end
    else
      # Same list as in index: no donation, or a pending donation
      @items = current_user.items.where(donation_id: [nil] + current_user.pending_donation_ids)
      render :index, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /items/1
  def update
  end

  # DELETE /items/1
  def destroy
    # Clear pending donations first, while this item still links to its donation.
    # The items changed, so the user must click "Submit items" again.
    current_user.clear_pending_donations
    @item.destroy
    session.delete(:items_submitted)
    redirect_to items_path, status: :see_other, notice: "Item removed."
  end

  private
    def set_item
      # Only the items of the logged-in user can be found
      @item = current_user.items.find(params.expect(:id))
    end

    def item_params
      params.require(:item).permit(photos: [])
    end
end
