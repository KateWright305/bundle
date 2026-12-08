class PickupsController < ApplicationController
  def index
    # policy_scope uses PickupPolicy::Scope: only the logged-in user's pickups
    @pickups = policy_scope(Pickup).includes(:driver, :donations)
  end

  def show
    @pickup = Pickup.includes(:driver, donations: :recipient)
                    .find(params[:id])
    authorize @pickup
  end

  def new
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

    if @pickup.collection_date.blank? || @pickup.address.blank? || @pickup.postal_code.blank?
      @pickup.errors.add(:collection_date, "is required.")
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

    # The donation is finished, so the next one starts fresh:
    # the Match tab is grey on the Upload page until "Submit items" is clicked.
    session.delete(:items_submitted)

    redirect_to pickup_path(@pickup),
                notice: "Pickup successfully created."

  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "PICKUP ERROR: #{e.message}"

    @pickup.errors.add(:base, e.message)

    render :new, status: :unprocessable_entity
  end

  private

  def pickup_params
    params.require(:pickup).permit(
      :driver_id,
      :collection_date,
      :time_slot,
      :address,
      :postal_code
    )
  end
end
