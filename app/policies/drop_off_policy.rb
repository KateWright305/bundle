class DropOffPolicy < ApplicationPolicy
  # user: the logged-in user (current_user)
  # record: the drop-off we are checking (@drop_off)

  # A drop-off has a user_id, so we compare it with the logged-in user.
  def show?
    record.user == user
  end

  # Only the owner, and only an upcoming drop-off that is not cancelled
  # (same rule as cancelling a collection in PickupPolicy).
  def cancel?
    show? && !record.cancelled? && record.estimated_date >= Date.current
  end

  # Only the owner, and only a cancelled drop-off.
  def recover_items?
    show? && record.cancelled?
  end
end
