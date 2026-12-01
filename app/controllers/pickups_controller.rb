class PickupsController < ApplicationController
  def index
    @pickups = Pickup.all
  end

  def show
    @pickup = Pickup.find(params[:id])
  end

  def new
    @pickup = Pickup.new
  end

  def create
    @pickup = Pickup.new(pickup_params)

    if @pickup.save
      redirect_to pickup_path(@pickup)
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def pickup_params
    params.require(:pickup).permit(:name, :vehicle)
  end
end
