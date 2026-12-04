class AddLogoToRecipients < ActiveRecord::Migration[8.1]
  def change
    add_column :recipients, :logo, :string
  end
end
