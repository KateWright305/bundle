class AddCancelledToDropOffs < ActiveRecord::Migration[8.1]
  def change
    # false by default: a drop-off stays active until the user cancels it (same as pickups)
    add_column :drop_offs, :cancelled, :boolean, default: false, null: false
  end
end
