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

  # Only the owner can change or remove the item, and only before it is given away
  # (once it is in a collection or a drop-off, it belongs to that donation).
  def update?
    record.user == user && !record.donated?
  end

  def destroy?
    record.user == user && !record.donated?
  end

  def remove_from_match?
    record.user == user && !record.donated?
  end
end
