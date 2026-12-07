class PickupPolicy < ApplicationPolicy
  # user: the logged-in user (current_user)
  # record: the pickup we are checking (@pickup)

  # Any logged-in user can schedule a pickup.
  def create?
    true
  end

  # A pickup has no user_id. It belongs to a user through its donations and items,
  # so we check that at least one of its items belongs to the logged-in user.
  def show?
    record.items.where(user: user).exists?
  end

  # Used by policy_scope(Pickup) in the index action:
  # it keeps only the pickups that hold donations of the logged-in user.
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(id: user.donations.pluck(:pickup_id))
    end
  end
end
