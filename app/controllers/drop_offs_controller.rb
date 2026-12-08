class DropOffsController < ApplicationController
  def new
    # Only the logged-in user's pending donations (no pickup and not a drop-off yet).
    # We never take donation ids from the URL.
    # includes loads the recipients and items in a few queries, instead of one query per donation.
    @donations = Donation.where(id: current_user.pending_donation_ids).includes(:recipient, :items)
  end
end
