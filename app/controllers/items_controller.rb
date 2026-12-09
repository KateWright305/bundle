class ItemsController < ApplicationController
  before_action :set_item, only: %i[show edit update destroy remove_from_match]

  # GET /items : the Donate page (form + "Your items")
  def index
    # Back on the Donate page, the items taken off the Match page with the ✕
    # can be matched again: we empty the list kept in the session.
    session.delete(:removed_from_match)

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
      # The items changed, so the user must click "Submit items" again,
      # and the old pending donations no longer match the items.
      session.delete(:items_submitted)
      current_user.clear_pending_donations

      # The photo analysis is slow, so it runs in a background job.
      # perform_later puts the job in a queue and returns straight away,
      # so the user gets the page back without waiting for the LLM.
      ItemAnalysisJob.perform_later(@item.id)
      redirect_to items_path, notice: "Item added. We are analysing the photo."
    else
      # Same list as in index: no donation, or a pending donation
      @items = current_user.items.where(donation_id: [nil] + current_user.pending_donation_ids)
      render :index, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /items/1
  # The edit form in the item card (Donate page). The user's values replace the LLM's.
  def update
    # A failed item gets its details from the user (Add details form), so it becomes completed.
    # The validations in Item then check that name, condition and categories are filled in.
    @item.analysis_status = "completed" if @item.analysis_status_failed?

    if @item.update(item_update_params)
      # The item changed, so the user must click "Submit items" again,
      # and a pending donation must not link this item to an old charity.
      session.delete(:items_submitted)
      current_user.clear_pending_donations

      redirect_to items_path, status: :see_other, notice: "Item updated."
    else
      redirect_to items_path, status: :see_other,
                              alert: "Item not updated: #{@item.errors.full_messages.to_sentence}"
    end
  end

  # DELETE /items/1
  def destroy
    # Clear pending donations first, while this item still links to its donation.
    # The items changed, so the user must click "Submit items" again.
    current_user.clear_pending_donations
    @item.destroy
    session.delete(:items_submitted)
    # Go back to the page the user clicked from (Donate page or Match page).
    # If the browser doesn't tell us that page, go to the Donate page.
    redirect_back_or_to items_path, status: :see_other, notice: "Item removed. Add an item to scan."
  end

  # PATCH /items/1/remove_from_match
  # Used by the ✕ on the Match page. The item is NOT deleted.
  # We keep its id in the session, and the Match page skips the items listed there.
  def remove_from_match
    # The matches changed, so the old pending donations no longer fit.
    current_user.clear_pending_donations

    session[:removed_from_match] ||= []
    session[:removed_from_match] << @item.id unless session[:removed_from_match].include?(@item.id)

    redirect_to donations_path, status: :see_other, notice: "Item removed from your matches. It is still in your items."
  end

  # PATCH /items/remove_all_from_match
  # Used by the "Remove all" button of one charity card on the Match page.
  def remove_all_from_match
    # The matches changed, so the old pending donations no longer fit.
    current_user.clear_pending_donations

    # current_user.items: a user can only remove their own items
    ids = current_user.items.where(id: params[:item_ids]).pluck(:id)

    session[:removed_from_match] ||= []
    session[:removed_from_match] = (session[:removed_from_match] + ids).uniq

    if ids.size == 1
      message = "Item removed from your matches. It is still in your items."
    else
      message = "Items removed from your matches. They are still in your items."
    end

    redirect_to donations_path, status: :see_other, notice: message
  end

  # DELETE /items/remove_unmatched
  # Used by the "I'll take them to an ecocentre" button of the "no match" card (Match page).
  # The items are deleted: no charity takes them, so they would stay on the Add item page forever.
  def remove_unmatched
    # current_user.items: a user can only delete their own items.
    # donation_id: nil: only items with no donation, so a matched or donated item is never deleted.
    items = current_user.items.where(id: params[:item_ids], donation_id: nil)
    count = items.count
    items.destroy_all

    if count == 1
      message = "Item removed from your list. Thank you for taking it to an ecocentre!"
    else
      message = "Items removed from your list. Thank you for taking them to an ecocentre!"
    end

    redirect_to donations_path, status: :see_other, notice: message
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

  # Only the fields the user can change in the edit form.
  # category_ids: [] because several categories can be checked.
  def item_update_params
    params.require(:item).permit(:name, :condition, category_ids: [])
  end
end
