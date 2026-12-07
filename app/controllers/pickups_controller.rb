class PickupsController < ApplicationController
  def index
    # policy_scope uses PickupPolicy::Scope: only the logged-in user's pickups
    @pickups = policy_scope(Pickup).includes(:driver, :donations)
  end

  def show
    @pickup = Pickup.includes(:driver, donations: :recipient)
                    .find(params[:id])
    # PickupPolicy checks that this pickup holds items of the logged-in user
    authorize @pickup
  end

  def new
    @pickup = Pickup.new
    authorize @pickup
    @pickup.driver = Driver.order("RANDOM()").first

    @donation_ids = params[:donation_ids]
  end

  def create
    @pickup = Pickup.new(pickup_params)
    authorize @pickup

    donation_ids = Array(params[:donation_ids])

    # Only the logged-in user's donations can be added to the pickup
    selected_donations = current_user.donations.where(
      id: donation_ids,
      pickup_id: nil,
      is_arrange_collection: false
    )

    if @pickup.collection_date.blank? || @pickup.address.blank? || @pickup.postal_code.blank?
      @pickup.errors.add(:collection_date, "is required.")
      @donation_ids = donation_ids
      load_donations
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

    redirect_to pickup_path(@pickup),
                notice: "Pickup successfully created."

  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "PICKUP ERROR: #{e.message}"

    @pickup.errors.add(:base, e.message)
    @donation_ids = Array(params[:donation_ids])

    load_donations

    render :new, status: :unprocessable_entity
  end

  private

  def load_donations
    # distinct: user.donations goes through items, so a donation
    # with 3 items would come back 3 times without it
    @donations = current_user.donations.where(
      pickup_id: nil,
      is_arrange_collection: false
    ).distinct.includes(:recipient)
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
end
