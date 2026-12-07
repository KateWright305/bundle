class DonationPolicy < ApplicationPolicy
  # user: the logged-in user (current_user)
  # record: the donation we are checking (@donation)

  # Any logged-in user can make a donation.
  def create?
    true
  end

  # A donation has no user_id. It belongs to a user through its items,
  # so we check that at least one of its items belongs to the logged-in user.
  def show?
    record.items.where(user: user).exists?
  end
end
