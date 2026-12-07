class ItemsController < ApplicationController
  before_action :set_item, only: %i[ show edit update destroy ]

  # GET /items : the Donate page (form + "Your items")
  def index
    @item = Item.new
    @items = current_user.items.where(donation_id: nil)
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
      # TODO: Move item analysis into a background job.
      # Replace the synchronous service call with:
      # ItemAnalysisJob.perform_later(@item.id)
      if ItemAnalysisService.new(@item).call
        redirect_to items_path, notice: "Item added."
      else
        redirect_to items_path, alert: "Item added, but we couldn't analyse the photo."
      end
    else
      @items = current_user.items.where(donation_id: nil)
      render :index, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /items/1
  # Used by the ✕ on the Match page: it sends removed_from_match: true.
  # The item is not deleted. It stays on the Donate page.
  def update
    if @item.update(item_params)
      redirect_to donations_path, status: :see_other, notice: "Item removed from your matches. Add an item to scan."
    else
      redirect_to donations_path, status: :see_other, alert: "We couldn't remove this item."
    end
  end

  # DELETE /items/1
  def destroy
    @item.destroy
    # Go back to the page the user clicked from (Donate page or Match page).
    # If the browser doesn't tell us that page, go to the Donate page.
    redirect_back_or_to items_path, status: :see_other, notice: "Item removed. Add an item to scan."
  end

  # PATCH /items/remove_all_from_match
  # Takes all the items of one charity card off the Match page.
  # The items are not deleted: they stay on the Donate page.
  # The button sends the ids of those items in params[:item_ids].
  def remove_all_from_match
    # current_user.items: a user can only change their own items.
    # donation_id: nil: items already in a donation are not changed.
    items = current_user.items.where(id: params[:item_ids], donation_id: nil)
    items.update_all(removed_from_match: true)

    redirect_to donations_path, status: :see_other, notice: "Items removed from your matches. Add an item to scan."
  end

  private
    def set_item
      # Only the items of the logged-in user can be found
      @item = current_user.items.find(params.expect(:id))
    end

    def item_params
      params.require(:item).permit(:removed_from_match, photos: [])
    end
end
