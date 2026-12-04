class RemoveFullnameFromUsers < ActiveRecord::Migration[8.1]
  def change
    remove_column :users, :fullname, :string, if_exists: true
  end
end
