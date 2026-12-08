class ItemAnalysisJob < ApplicationJob
  # Gives us dom_id (like in the views), to find the item card on the page.
  include ActionView::RecordIdentifier

  queue_as :default

  # If the LLM provider is busy or down, run the job again after 5 seconds.
  # attempts: 3 means 3 tries in total (the first one + 2 retries).
  # The block runs only if the last try also fails.
  # job is this ItemAnalysisJob, and job.arguments.first is the item_id given to perform_later.
  retry_on(*ItemAnalysisService::TEMPORARY_ERRORS, wait: 5.seconds, attempts: 3) do |job, error|
    job.mark_item_as_failed(job.arguments.first, error)
  end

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

  # Called by retry_on (above) when all the tries failed.
  # The status "failed" tells the app that the user must fill in the details.
  # This method is public because retry_on calls it from outside the job.
  def mark_item_as_failed(item_id, error)
    item = Item.find_by(id: item_id)
    return if item.nil?

    item.analysis_status_failed!
    Rails.logger.error("Item #{item.id} analysis failed after 3 tries: #{error.class}")

    # The card now shows that the analysis is not available, instead of "in progress".
    broadcast_item_card(item)
    # A failed item must get its details first, so the "Submit items" button hides.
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

  # Sends the "Submit items" area again, because this item's new status can show or hide the button.
  # The partial decides, from all the items on the Donate page.
  def broadcast_submit_button(item)
    user = item.user
    # Same list as ItemsController#index: no donation, or a pending donation.
    items = user.items.where(donation_id: [nil] + user.pending_donation_ids)

    Turbo::StreamsChannel.broadcast_replace_to(
      [user, :items],
      target: "submit_items",
      partial: "items/submit_items_button",
      locals: { items: items }
    )
  end
end
