class ItemsController < ApplicationController
  before_action :set_item, only: %i[ show edit update destroy ]

  # GET /items or /items.json
  def index
    @items = Item.all
  end

  # GET /items/1 or /items/1.json
  def show
  end

  # GET /items/new
  def new
    @item = Item.new
    @items = current_user.items.where(donation_id: nil)
  end

  # GET /items/1/edit
  def edit
  end

  # POST /items or /items.json
  def create
    @item = Item.new(item_params)
    @item.user = current_user

    if @item.save
      redirect_to new_item_path, notice: "Item added."
    else
      @items = current_user.items.where(donation_id: nil)
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /items/1 or /items/1.json
  def update

  end

  # DELETE /items/1 or /items/1.json
  def destroy
    @item.destroy
    redirect_to new_item_path, status: :see_other, notice: "Item removed."
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_item
      @item = Item.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def item_params
      params.require(:item).permit(:name, :description, :condition, :suggested_value, photos: [], category_ids: [])
    end
end
