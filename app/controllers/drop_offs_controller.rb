class DropOffsController < ApplicationController
  def show
    # includes loads the donations, their charities and their items in a few queries.
    @drop_off = DropOff.includes(donations: %i[recipient items]).find(params[:id])
    # DropOffPolicy checks that this drop-off belongs to the logged-in user
    authorize @drop_off

    # Optional contribution card, same as the collection: one donation per charity,
    # so one match per donation. $2 per donation + $2 service fee
    @matches_count = @drop_off.donations.size
    @contribution = (2 * @matches_count) + 2
  end

  def new
    # The user is on the Drop-off page, so the tabs say "Drop-off" from now on
    session[:journey] = "drop_off"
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
    return redirect_to(donations_path, alert: "There are no matched items to drop off.") if donations.empty?

    @drop_off = DropOff.new(user: current_user)

    # Same as PickupsController#create, but for a drop-off: save the drop-off,
    # then link the donations to it. pickup_id stays empty because there is no pickup.
    # If one of the two fails, the transaction undoes both.
    DropOff.transaction do
      @drop_off.save!
      donations.update_all(drop_off_id: @drop_off.id)
    end

    # Emails to the donor and to each charity (not really sent for now, see DonationMailer)
    DonationMailer.with(user: current_user, drop_off: @drop_off).drop_off_confirmation.deliver_now
    @drop_off.donations.each do |donation|
      DonationMailer.with(donation: donation).charity_notification.deliver_now
    end

    # The donation is finished, so the next one starts fresh:
    # the Match tab is grey on the Upload page until "Match items" is clicked.
    session.delete(:items_submitted)

    redirect_to drop_off_path(@drop_off), notice: "Drop-off confirmed."
  end

  # PATCH /drop_offs/1/cancel
  # The drop-off is NOT deleted: it stays on My donations, greyed, with its items.
  def cancel
    @drop_off = DropOff.find(params[:id])
    # DropOffPolicy#cancel? checks the owner and that the drop-off is upcoming
    authorize @drop_off

    if @drop_off.update(cancelled: true)
      redirect_to pickups_path, status: :see_other,
                                notice: "Drop-off cancelled. Your items are kept: you can recover them below."
    else
      redirect_to pickups_path, status: :see_other, alert: "We couldn't cancel this drop-off."
    end
  end

  # PATCH /drop_offs/1/recover_items
  def recover_items
    @drop_off = DropOff.find(params[:id])
    # DropOffPolicy#recover_items? checks the owner and that the drop-off is cancelled
    authorize @drop_off

    @drop_off.recover_items

    # The items changed, so the user must click "Match items" again.
    session.delete(:items_submitted)

    redirect_to items_path, status: :see_other, notice: "Items recovered. They are back in your items."
  end
end
