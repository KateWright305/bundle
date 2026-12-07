class AddRemovedFromMatchToItems < ActiveRecord::Migration[8.1]
  def change
    # false by default: a new item shows on the Match page
    add_column :items, :removed_from_match, :boolean, default: false, null: false
  end
end
