class DropOffsController < ApplicationController
  def new
    # Only the logged-in user's pending donations (no pickup and not a drop-off yet).
    # We never take donation ids from the URL.
    # includes loads the recipients and items in a few queries, instead of one query per donation.
    @donations = Donation.where(id: current_user.pending_donation_ids).includes(:recipient, :items)
  end

  def create
    # Same rule as the new action: only the logged-in user's pending donations,
    # never ids from the URL.
    donations = Donation.where(id: current_user.pending_donation_ids)

    # Nothing to drop off (for example, the page was open in two tabs): don't change anything.
    if donations.empty?
      redirect_to donations_path, alert: "There are no matched items to drop off."
      return
    end

    # Same as PickupsController#create, but for a drop-off:
    # is_drop_off becomes true, and pickup_id stays empty because there is no pickup.
    Donation.transaction do
      donations.update_all(is_drop_off: true)
    end

    # The donation is finished, so the next one starts fresh:
    # the Match tab is grey on the Upload page until "Submit items" is clicked.
    session.delete(:items_submitted)

    redirect_to items_path, notice: "Drop-off confirmed. Thank you for your donation!"
  end
end
