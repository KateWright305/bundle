# Shows the emails in the browser without sending them:
# http://localhost:3000/rails/mailers/donation_mailer
# It uses the last pickup and drop-off of the database.
class DonationMailerPreview < ActionMailer::Preview
  def pickup_confirmation
    pickup = Pickup.last
    user = pickup.items.first.user
    DonationMailer.with(user: user, pickup: pickup).pickup_confirmation
  end

  def pickup_updated
    pickup = Pickup.last
    user = pickup.items.first.user
    DonationMailer.with(user: user, pickup: pickup).pickup_updated
  end

  def drop_off_confirmation
    drop_off = DropOff.last
    DonationMailer.with(user: drop_off.user, drop_off: drop_off).drop_off_confirmation
  end

  def charity_notification
    donation = Donation.where.not(pickup_id: nil).or(Donation.where.not(drop_off_id: nil)).last
    DonationMailer.with(donation: donation).charity_notification
  end
end
