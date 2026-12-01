class CreateRecipients < ActiveRecord::Migration[8.1]
  def change
    create_table :recipients do |t|
      t.string :title
      t.text :address
      t.text :overview

      t.timestamps
    end
  end
end
