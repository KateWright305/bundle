class AddUserAndApprovedToRecipients < ActiveRecord::Migration[8.1]
  def change
    # null: true, because the charities that already exist have no user account.
    add_reference :recipients, :user, null: true, foreign_key: true

    # Step 1: add the column with default true,
    # so the charities that already exist are marked as approved.
    add_column :recipients, :approved, :boolean, default: true, null: false
    # Step 2: change the default to false,
    # so every new charity starts as "pending approval".
    change_column_default :recipients, :approved, from: true, to: false
  end
end
