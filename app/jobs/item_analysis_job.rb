class ItemAnalysisJob < ApplicationJob
  # Gives us dom_id (like in the views), to find the item card on the page.
  include ActionView::RecordIdentifier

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

    broadcast_item_card(item)
    broadcast_submit_button(item)
  end

  private

  # Sends the new card to the Donate page, so the user sees the result without a refresh.
  # [item.user, :items] is the same stream name as turbo_stream_from in items/index.html.erb.
  # target: the id of the card to replace, e.g. "item_12".
  def broadcast_item_card(item)
    Turbo::StreamsChannel.broadcast_replace_to(
      [item.user, :items],
      target: dom_id(item),
      partial: "items/item_card",
      locals: { item: item }
    )
  end

  # If the analysis worked, at least one item is analysed now,
  # so the "Submit items" button can be shown.
  def broadcast_submit_button(item)
    return unless item.analysis_status_completed?

    Turbo::StreamsChannel.broadcast_replace_to(
      [item.user, :items],
      target: "submit_items",
      partial: "items/submit_items_button",
      locals: { show_button: true }
    )
  end
end
