class AddIsDropOffToDonations < ActiveRecord::Migration[8.1]
  def change
    add_column :donations, :is_drop_off, :boolean, default: false, null: false
  end
end
