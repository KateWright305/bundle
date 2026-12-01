class AddReferencesToPickups < ActiveRecord::Migration[8.1]
  def change
    add_reference :pickups, :driver, null: false, foreign_key: true
  end
end
