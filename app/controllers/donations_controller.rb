class DonationsController < ApplicationController
  def index
    # Ids of the items the user took off the Match page with the ✕ (see ItemsController#remove_from_match)
    removed_ids = session[:removed_from_match] || []
    @items = current_user.items.where(donation_id: nil).where.not(id: removed_ids)
    @matches = {}
    @pairs = {}

    @items.each do |item|
      recipient = Recipient.joins(:categories).where(categories: { id: item.category_ids }).first
      next unless recipient

      @matches[recipient] ||= []
      @matches[recipient] << item
      @pairs[item.id] = recipient.id
    end
  end

  def show
    @donation = Donation.find(params[:id])
  end

  def new
    @donation = Donation.new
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
end
