class ItemsController < ApplicationController
  before_action :set_item, only: %i[ show edit update destroy remove_from_match ]

  # GET /items : the Donate page (form + "Your items")
  def index
    # Back on the Donate page, the items taken off the Match page with the ✕
    # can be matched again: we empty the list kept in the session.
    session.delete(:removed_from_match)

    @item = Item.new
    @items = current_user.items.where(donation_id: nil)
  end

  # GET /items/1
  def show
  end

  # GET /items/new
  def new
    @item = Item.new
    authorize @item
  end

  # GET /items/1/edit
  def edit
  end

  # POST /items
  def create
    @item = Item.new(item_params)
    @item.user = current_user
    authorize @item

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
  def update
  end

  # DELETE /items/1
  def destroy
    @item.destroy
    # Go back to the page the user clicked from (Donate page or Match page).
    # If the browser doesn't tell us that page, go to the Donate page.
    redirect_back_or_to items_path, status: :see_other, notice: "Item removed. Add an item to scan."
  end

  # PATCH /items/1/remove_from_match
  # Used by the ✕ on the Match page. The item is NOT deleted.
  # We keep its id in the session (a small storage Rails keeps for each user
  # between pages), and the Match page skips the items listed there.
  def remove_from_match
    session[:removed_from_match] ||= []
    session[:removed_from_match] << @item.id unless session[:removed_from_match].include?(@item.id)

    redirect_to donations_path, status: :see_other, notice: "Item removed from your matches. It is still in your items."
  end

  # PATCH /items/remove_all_from_match
  # Used by the "Remove all" button of one charity card on the Match page.
  # The button sends the ids of the card's items in params[:item_ids].
  # Like remove_from_match, the items are NOT deleted: their ids go in the session.
  def remove_all_from_match
    # current_user.items: a user can only remove their own items
    ids = current_user.items.where(id: params[:item_ids]).pluck(:id)

    session[:removed_from_match] ||= []
    session[:removed_from_match] = (session[:removed_from_match] + ids).uniq

    redirect_to donations_path, status: :see_other,
                                notice: "Items removed from your matches. They are still in your items."
  end

  private
    def set_item
      @item = Item.find(params.expect(:id))
      # ItemPolicy checks that the logged-in user owns this item
      authorize @item
    end

    def item_params
      params.require(:item).permit(photos: [])
    end
end
