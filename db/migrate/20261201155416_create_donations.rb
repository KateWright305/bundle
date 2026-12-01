class CreateDonations < ActiveRecord::Migration[8.1]
  def change
    create_table :donations do |t|
      t.boolean :is_arrange_collection
      t.datetime :timeslot

      t.timestamps
    end
  end
end
