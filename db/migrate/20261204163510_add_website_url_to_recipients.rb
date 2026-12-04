class AddWebsiteUrlToRecipients < ActiveRecord::Migration[8.1]
  def change
    add_column :recipients, :website_url, :string
  end
end
