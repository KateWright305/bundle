class CreateDropOffs < ActiveRecord::Migration[8.1]
  def change
    create_table :drop_offs do |t|
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
