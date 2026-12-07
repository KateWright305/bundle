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
  def update
  end

  # DELETE /items/1
  def destroy
    @item.destroy
    redirect_to items_path, status: :see_other, notice: "Item removed."
  end

  # DELETE /items/destroy_all
  # Removes all the items of one charity card on the Match page.
  # The button sends the ids of those items in params[:item_ids].
  def destroy_all
    # current_user.items: a user can only remove their own items.
    # donation_id: nil: items already in a donation are kept.
    items = current_user.items.where(id: params[:item_ids], donation_id: nil)
    items.destroy_all

    redirect_to donations_path, status: :see_other, notice: "Items removed. Add an item to scan."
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
