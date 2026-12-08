class ItemAnalysisJob < ApplicationJob
  queue_as :default

  # Runs after the page has been sent to the user.
  # ItemsController#create starts it with: ItemAnalysisJob.perform_later(item.id)
  def perform(item_id)
    # find_by returns nil (instead of an error) if the item no longer exists.
    # This can happen if the user removed the item before the job started.
    item = Item.find_by(id: item_id)
    return if item.nil?

    # The service sends the photo to the LLM and saves the name, description,
    # condition and categories on the item.
    ItemAnalysisService.new(item).call
  end
end
