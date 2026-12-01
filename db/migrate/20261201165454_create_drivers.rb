class CreateDrivers < ActiveRecord::Migration[8.1]
  def change
    create_table :drivers do |t|
      t.string :name
      t.string :vehicle, null: true

      t.timestamps
    end
  end
end
