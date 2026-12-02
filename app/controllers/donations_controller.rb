class DonationsController < ApplicationController
  def index
    @donations = Donation.all
  end

  def show
    @donation = Donation.find(params[:id])
  end

  def new
    @donation = Donation.new
  end

  def create
    @donation = Donation.new(donation_params)

    if @donation.save
      redirect_to donation_path(@donation)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def collect
    @donation = Donation.find(params[:id])
    @pickup = Pickup.new
  end

  def create_collection
    @donation = Donation.find(params[:id])
    @pickup = Pickup.new(collection_params)

    if @pickup.save
      @donation.update(
        pickup: @pickup,
        is_arrange_collection: true
      )

      redirect_to donation_path(@donation),
                  notice: "Collection successfully scheduled."
    else
      render :collect, status: :unprocessable_entity
    end
  end

  private

  def collection_params
    params.require(:pickup).permit(
      :collection_date,
      :time_slot,
      :address,
      :postal_code,
      :city
    )
  end

  def donation_params
    params.require(:donation).permit(:is_arrange_collection, :starts_at, :ends_at)
  end
end
