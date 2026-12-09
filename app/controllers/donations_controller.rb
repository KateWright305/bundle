class DonationsController < ApplicationController
  def index
    # Remember that the user has reached the Match page, so the Match tab
    # stays clickable on the Upload page until their items change.
    session[:items_submitted] = true

    # Ids of the items the user took off the Match page with the ✕ (see ItemsController#remove_from_match)
    removed_ids = session[:removed_from_match] || []

    # Items not given away yet: no donation, or a pending donation
    # (no pickup and not a drop-off yet), minus the ones taken off with the ✕.
    @items = current_user.items.where(donation_id: [nil] + current_user.pending_donation_ids).where.not(id: removed_ids)
    # true if the user has clicked "Arrange a collection" and has not changed their items since
    @has_pending_donations = current_user.pending_donation_ids.any?
    # true if the user chose "Drop-off myself": the third tab says "Drop-off" instead of "Collect"
    @drop_off_journey = @has_pending_donations && session[:journey] == "drop_off"

    @matches = {}
    @pairs = {}
    # Items that no organisation accepts (shown in the "no match" card)
    @unmatched = []

    @items.each do |item|
      recipient = best_recipient_for(item)

      # No organisation takes this category: keep the item aside instead of skipping it
      if recipient.nil?
        @unmatched << item
        next
      end

      @matches[recipient] ||= []
      @matches[recipient] << item
      @pairs[item.id] = recipient.id
    end
  end

  def show
    @donation = Donation.find(params[:id])
    # DonationPolicy checks that this donation holds items of the logged-in user
    authorize @donation
  end

  def new
    @donation = Donation.new
    authorize @donation
  end

  def create
    pairs = params[:matches]
    return redirect_to(donations_path, alert: "No matches to arrange.") if pairs.blank?

    # Replace any pending donations from an earlier "Arrange a collection",
    # so every item has no donation again before we create the new ones.
    current_user.clear_pending_donations

    items_by_recipient = {}

    pairs.each do |item_id, recipient_id|
      item = current_user.items.find_by(id: item_id, donation_id: nil)
      # The id comes from the browser, so we also check that the charity is approved.
      recipient = Recipient.find_by(id: recipient_id, approved: true)

      if item.nil? || recipient.nil? || (item.category_ids & recipient.category_ids).empty?
        redirect_to donations_path, alert: "Those matches are no longer valid. Please check them again."
        return
      end

      items_by_recipient[recipient] ||= []
      items_by_recipient[recipient] << item
    end

    Donation.transaction do
      items_by_recipient.each do |recipient, items|
        Donation.create!(recipient: recipient, items: items)
      end
    end

    # The next page finds these new pending donations itself (current_user.pending_donation_ids).
    # Params always arrive as strings, so the "Drop-off myself" button sends "true".
    if params[:drop_off] == "true"
      session[:journey] = "drop_off"
      redirect_to new_drop_off_path
    else
      session[:journey] = "collect"
      redirect_to new_pickup_path
    end
  end

  private

  def best_recipient_for(item)
    # approved: true, so a charity waiting for approval is never chosen.
    candidates = Recipient.joins(:categories).where(approved: true, categories: { id: item.category_ids }).distinct.to_a

    fewest_categories = candidates.map { |recipient| recipient.categories.count }.min
    specialists = candidates.select { |recipient| recipient.categories.count == fewest_categories }

    specialists.min_by { |recipient| confirmed_donations_count(recipient) }
  end

  # Donations the recipient will really get:
  # a pickup that is not cancelled, or a drop-off that is not cancelled
  def confirmed_donations_count(recipient)
    picked_up = recipient.donations.joins(:pickup).where(pickups: { cancelled: false }).count
    dropped_off = recipient.donations.joins(:drop_off).where(drop_offs: { cancelled: false }).count
    picked_up + dropped_off
  end
end
