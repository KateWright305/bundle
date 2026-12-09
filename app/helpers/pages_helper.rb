module PagesHelper
  # Short name of a charity: "Sun Youth (Jeunesse au Soleil)" becomes "Sun Youth".
  # It removes the space and everything from the first "(" to the end.
  def short_name(recipient)
    recipient.title.sub(/\s*\(.*\z/, "")
  end
end
