class AddAnalysisStatusToItems < ActiveRecord::Migration[8.1]
  def change
    add_column :items, :analysis_status, :string, default: "pending", null: false
  end
end
