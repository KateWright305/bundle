class ItemPolicy < ApplicationPolicy
  # user: the logged-in user (current_user)
  # record: the item we are checking (@item)

  # Any logged-in user can add an item.
  def create?
    true
  end

  # Only the owner of the item can see it, change it or remove it.
  def show?
    record.user == user
  end

  def update?
    record.user == user
  end

  def destroy?
    record.user == user
  end

  def remove_from_match?
    record.user == user
  end
end
