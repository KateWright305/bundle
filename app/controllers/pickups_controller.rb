class PickupsController < ApplicationController
  def index
    @pickups = Pickup.includes(:driver, :donations)
  end

  def show
    @pickup = Pickup.includes(:driver, donations: :recipient)
                    .find(params[:id])
  end

  def new
    @pickup = Pickup.new
    @pickup.driver = Driver.first

    @donation_ids = params[:donation_ids]
  end

  def create
    @pickup = Pickup.new(pickup_params)

    donation_ids = Array(params[:donation_ids])

    selected_donations = Donation.where(
      id: donation_ids,
      pickup_id: nil,
      is_arrange_collection: false
    )

    if donation_ids.empty? || selected_donations.count != donation_ids.count
      @pickup.errors.add(:base, "Please select valid donations.")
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

      current_user.update!(
        address: @pickup.address,
        postal_code: @pickup.postal_code
      )
    end

    redirect_to pickup_path(@pickup),
                notice: "Pickup successfully created."

  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "PICKUP ERROR: #{e.message}"

    @pickup.errors.add(:base, e.message)
    load_donations
    render :new, status: :unprocessable_entity
  end

  private

  def load_donations
    @donations = Donation.where(
      pickup_id: nil,
      is_arrange_collection: false
    ).includes(:recipient)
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
