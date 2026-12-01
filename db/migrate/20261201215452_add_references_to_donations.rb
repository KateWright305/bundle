class AddReferencesToDonations < ActiveRecord::Migration[8.1]
  def change
    add_reference :donations, :recipient, null: false, foreign_key: true
    add_reference :donations, :pickup, null: true, foreign_key: true
  end
end
