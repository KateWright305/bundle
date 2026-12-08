class DropOffPolicy < ApplicationPolicy
  # user: the logged-in user (current_user)
  # record: the drop-off we are checking (@drop_off)

  # A drop-off has a user_id, so we compare it with the logged-in user.
  def show?
    record.user == user
  end
end
