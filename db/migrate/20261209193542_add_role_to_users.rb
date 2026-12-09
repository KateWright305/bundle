class AddRoleToUsers < ActiveRecord::Migration[8.1]
  def change
    # Every user is a "donor" unless we say otherwise.
    # The default also fills in "donor" for the users that already exist.
    add_column :users, :role, :string, default: "donor", null: false
  end
end
