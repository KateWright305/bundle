class RecipientPolicy < ApplicationPolicy
  # user: the logged-in user (current_user)
  # record: the recipient we are checking (@recipient)

  # Only an admin can see the list of charities waiting for approval.
  def index?
    user.role == "admin"
  end

  # A charity user can only see their own charity profile.
  # An admin can see every charity profile.
  def show?
    record.user == user || user.role == "admin"
  end

  # Only a charity user can create a charity profile,
  # and only if they don't have one yet.
  # new? uses this method too (see ApplicationPolicy).
  def create?
    user.role == "charity" && user.recipient.nil?
  end

  # Only an admin can approve a charity.
  def update?
    user.role == "admin"
  end
end
