class DonationsController < ApplicationController
  def index
    # Ids of the items the user took off the Match page with the ✕ (see ItemsController#remove_from_match)
    removed_ids = session[:removed_from_match] || []
    @items = current_user.items.where(donation_id: nil).where.not(id: removed_ids)
    @matches = {}
    @pairs = {}

    @items.each do |item|
      recipient = best_recipient_for(item)
      next unless recipient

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

    items_by_recipient = {}

    pairs.each do |item_id, recipient_id|
      item = current_user.items.find_by(id: item_id, donation_id: nil)
      recipient = Recipient.find_by(id: recipient_id)

      if item.nil? || recipient.nil? || (item.category_ids & recipient.category_ids).empty?
        redirect_to donations_path, alert: "Those matches are no longer valid. Please check them again."
        return
      end

      items_by_recipient[recipient] ||= []
      items_by_recipient[recipient] << item
    end

    donation_ids = []

    Donation.transaction do
      items_by_recipient.each do |recipient, items|
        donation = Donation.create!(recipient: recipient, items: items)
        donation_ids << donation.id
      end
    end

    redirect_to new_pickup_path(donation_ids: donation_ids)
  end

  private

  def best_recipient_for(item)

    candidates = Recipient.joins(:categories).where(categories: { id: item.category_ids }).distinct.to_a

    fewest_categories = candidates.map { |recipient| recipient.categories.count }.min
    specialists = candidates.select { |recipient| recipient.categories.count == fewest_categories }

    specialists.min_by { |recipient| recipient.donations.where.not(pickup_id: nil).count }
  end
end
