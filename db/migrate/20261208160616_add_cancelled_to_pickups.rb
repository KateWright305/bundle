class AddCancelledToPickups < ActiveRecord::Migration[8.1]
  def change
    # false by default: a pickup stays active until the user cancels it
    add_column :pickups, :cancelled, :boolean, default: false, null: false
  end
end
