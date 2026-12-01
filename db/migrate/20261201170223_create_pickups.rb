class CreatePickups < ActiveRecord::Migration[8.1]
  def change
    create_table :pickups do |t|
      t.timestamps

    end
  end
end
