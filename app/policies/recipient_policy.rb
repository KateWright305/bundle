class RecipientPolicy < ApplicationPolicy
  # user: the logged-in user (current_user)
  # record: the recipient we are checking (@recipient)

  # A charity user can only see their own charity profile.
  def show?
    record.user == user
  end

  # Only a charity user can create a charity profile,
  # and only if they don't have one yet.
  # new? uses this method too (see ApplicationPolicy).
  def create?
    user.role == "charity" && user.recipient.nil?
  end
end
