class PickupsController < ApplicationController
  before_action :set_pickup, only: %i[edit update cancel recover_items]

  def index
    # policy_scope uses PickupPolicy::Scope: only the logged-in user's pickups
    pickups = policy_scope(Pickup).includes(:driver, donations: %i[recipient items])

    # Not cancelled: these are split into upcoming and past below
    drop_offs = current_user.drop_offs.where(cancelled: false).includes(donations: %i[recipient items])

    # A drop-off's estimated date is one week after it was confirmed (DropOff#estimated_date).
    # So it is upcoming if it was confirmed on this day one week ago, or later.
    one_week_ago = (Date.current - 7).beginning_of_day

    # Upcoming: not cancelled, today or later
    @upcoming = pickups.where(cancelled: false).where("collection_date >= ?", Date.current).order(:collection_date)
    @upcoming_drop_offs = drop_offs.where("created_at >= ?", one_week_ago).order(:created_at)

    # Past donations: collections and drop-offs whose date has passed, in one list
    past_pickups = pickups.where(cancelled: false).where("collection_date < ?", Date.current)
    past_drop_offs = drop_offs.where("created_at < ?", one_week_ago)
    @history = newest_first(past_pickups, past_drop_offs)

    # Cancelled: collections and drop-offs in one list, shown greyed, the items are kept
    cancelled_drop_offs = current_user.drop_offs.where(cancelled: true).includes(donations: %i[recipient items])
    @cancelled = newest_first(pickups.where(cancelled: true), cancelled_drop_offs)


    # The tab and the filter chosen with the links at the top of the page.
    # Anything else in the URL falls back to the default: upcoming, all types.
    @tab = params[:tab]
    @tab = "upcoming" unless %w[upcoming past cancelled].include?(@tab)
    @type = params[:type]
    @type = "all" unless %w[all pickups drop_offs].include?(@type)

    # The list of the chosen tab, collections and drop-offs together
    if @tab == "past"
      @donations = @history
    elsif @tab == "cancelled"
      @donations = @cancelled
    else
      # Upcoming: the soonest first
      @donations = newest_first(@upcoming, @upcoming_drop_offs).reverse
    end

    # The filter keeps only the collections or only the drop-offs.
    # grep(Pickup) keeps the elements of the list that are a Pickup (same as select with is_a?).
    if @type == "pickups"
      @donations = @donations.grep(Pickup)
    elsif @type == "drop_offs"
      @donations = @donations.grep(DropOff)
    end
  end

  def show
    @pickup = Pickup.includes(:driver, donations: :recipient)
                    .find(params[:id])
    authorize @pickup

    # Optional contribution card: one donation per charity, so one match per donation.
    # $2 per donation + $2 service fee
    @matches_count = @pickup.donations.size
    @contribution = (2 * @matches_count) + 2
  end

  def new
    # The user is on the Collect page, so the tabs say "Collect" from now on
    session[:journey] = "collect"
    @pickup = Pickup.new
    authorize @pickup
    @pickup.driver = Driver.order("RANDOM()").first
  end

  def create
    @pickup = Pickup.new(pickup_params)
    authorize @pickup

    # Only the logged-in user's eligible pending donations
    # from their last "Arrange a collection".
    selected_donations = current_user.donations.where(
      id: current_user.pending_donation_ids,
      pickup_id: nil,
      is_arrange_collection: false
    )

    # Nothing to collect: don't save an empty pickup.
    if selected_donations.empty?
      redirect_to donations_path, alert: "There are no matched items to collect. Please arrange a collection first."
      return
    end

    # Check each field on its own, so the message names what is really missing.
    if @pickup.collection_date.blank?
      @pickup.errors.add(:collection_date, "is required.")
    end

    # The address and the postal code are both filled in when the user picks an address,
    # so one message about the address is enough.
    if @pickup.address.blank? || @pickup.postal_code.blank?
      @pickup.errors.add(:address, "is required.")
    end

    if @pickup.errors.any?
      render :new, status: :unprocessable_entity
      return
    end

    Pickup.transaction do
      @pickup.save!

      selected_donations.update_all(
        pickup_id: @pickup.id,
        is_arrange_collection: true
      )
    end

    # Emails to the donor and to each charity (not really sent for now, see DonationMailer)
    DonationMailer.with(user: current_user, pickup: @pickup).pickup_confirmation.deliver_now
    @pickup.donations.each do |donation|
      DonationMailer.with(donation: donation).charity_notification.deliver_now
    end

    # The donation is finished, so the next one starts fresh:
    # the Match tab is grey on the Upload page until "Match items" is clicked.
    session.delete(:items_submitted)

    redirect_to pickup_path(@pickup),
                notice: "Pickup successfully created."
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "PICKUP ERROR: #{e.message}"

    # save! has already put the validation errors in @pickup.errors,
    # so we don't add e.message again (it showed the same error twice).
    render :new, status: :unprocessable_entity
  end

  # GET /pickups/1/edit
  def edit
  end

  # PATCH/PUT /pickups/1
  def update
    if @pickup.update(pickup_update_params)
      # Email to the donor only if the date, time or address really changed
      # (not really sent for now, see DonationMailer)
      DonationMailer.with(user: current_user, pickup: @pickup).pickup_updated.deliver_now if @pickup.saved_changes?

      redirect_to pickups_path, status: :see_other, notice: "Collection updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # PATCH /pickups/1/cancel
  # The pickup is NOT deleted: it stays on My donations, greyed, with its items.
  def cancel
    if @pickup.update(cancelled: true)
      redirect_to pickups_path, status: :see_other,
                                notice: "Collection cancelled. Your items are kept: you can recover them below."
    else
      redirect_to pickups_path, status: :see_other, alert: "We couldn't cancel this collection."
    end
  end

  # PATCH /pickups/1/recover_items
  def recover_items
    @pickup.recover_items

    # The items changed, so the user must click "Match items" again.
    session.delete(:items_submitted)

    redirect_to items_path, status: :see_other, notice: "Items recovered. They are back in your items."
  end

  private

  # Puts pickups and drop-offs in one array, sorted by their date, newest first.
  # Used for both the Past donations list and the Cancelled list.
  # Pickups and drop-offs are different models, so we read each one's date ourselves.
  def newest_first(pickups, drop_offs)
    all_donations = pickups.to_a + drop_offs.to_a

    sorted = all_donations.sort_by do |past_donation|
      if past_donation.is_a?(Pickup)
        past_donation.collection_date
      else
        past_donation.estimated_date
      end
    end

    sorted.reverse
  end

  def set_pickup
    @pickup = Pickup.find(params[:id])
    # PickupPolicy checks the owner and, for edit / update / cancel, that the pickup is upcoming
    authorize @pickup
  end

  def pickup_params
    params.require(:pickup).permit(
      :driver_id,
      :collection_date,
      :time_slot,
      :address,
      :postal_code
    )
  end

  def pickup_update_params
    params.require(:pickup).permit(
      :collection_date,
      :time_slot,
      :address,
      :postal_code
    )
  end
end
