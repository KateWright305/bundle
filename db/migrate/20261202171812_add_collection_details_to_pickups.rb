class AddCollectionDetailsToPickups < ActiveRecord::Migration[8.1]
  def change
    add_column :pickups, :collection_date, :date
    add_column :pickups, :time_slot, :string
    add_column :pickups, :address, :string
    add_column :pickups, :postal_code, :string
  end
end
