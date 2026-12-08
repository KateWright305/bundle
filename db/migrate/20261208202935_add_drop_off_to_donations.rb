class AddDropOffToDonations < ActiveRecord::Migration[8.1]
  def change
    # null: true, because most donations have no drop-off (pending ones, or ones with a pickup)
    add_reference :donations, :drop_off, null: true, foreign_key: true
  end
end
