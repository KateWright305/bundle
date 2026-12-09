class AddUniqueIndexToRecipientsUserId < ActiveRecord::Migration[8.1]
  def change
    # Replace the normal index on user_id with a unique one.
    # The database will then refuse two recipients with the same user_id.
    # Many recipients with no user (NULL) are still allowed.
    remove_index :recipients, :user_id
    add_index :recipients, :user_id, unique: true
  end
end
