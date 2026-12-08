class RemoveIsDropOffFromDonations < ActiveRecord::Migration[8.1]
  def change
    # A drop-off is now saved with drop_off_id, so this boolean is no longer needed.
    # The type, default and null are written here so the migration can be rolled back.
    remove_column :donations, :is_drop_off, :boolean, default: false, null: false
  end
end
