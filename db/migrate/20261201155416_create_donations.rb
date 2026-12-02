class CreateDonations < ActiveRecord::Migration[8.0]
  def change
    create_table :donations do |t|
      t.boolean :is_arrange_collection, null: false, default: false
      t.datetime :starts_at
      t.datetime :ends_at

      t.timestamps
    end
  end
end
