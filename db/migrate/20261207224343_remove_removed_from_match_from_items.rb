class RemoveRemovedFromMatchFromItems < ActiveRecord::Migration[8.1]
  def change
    # The type, default and null are written here so that a rollback
    # can create the column again exactly as it was.
    remove_column :items, :removed_from_match, :boolean, default: false, null: false
  end
end
