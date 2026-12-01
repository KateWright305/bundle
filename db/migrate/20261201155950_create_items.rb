class CreateItems < ActiveRecord::Migration[8.1]
  def change
    create_table :items do |t|
      t.string :name
      t.text :description
      t.string :condition
      t.decimal :suggested_value, precision: 10, scale: 2

      t.timestamps
    end
  end
end
