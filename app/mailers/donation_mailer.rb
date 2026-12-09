# The emails sent when a donation is confirmed (pickup or drop-off).
# For now no email is really sent: perform_deliveries is false in development
# and production. To see the emails, open http://localhost:3000/rails/mailers
class DonationMailer < ApplicationMailer
  # The charities have no email in the database yet, so their emails go to one
  # team inbox. To do when real sending is set up: add an email to recipients.
  CHARITY_INBOX = "charities@projectbundle.online"

  # To the donor, after "Arrange a collection" is confirmed
  def pickup_confirmation
    @user = params[:user]
    @pickup = params[:pickup]
    mail(to: @user.email, subject: "Your bundle. collection is confirmed")
  end

  # To the donor, after the date, time or address of a collection is changed
  def pickup_updated
    @user = params[:user]
    @pickup = params[:pickup]
    mail(to: @user.email, subject: "Your bundle. collection has been updated")
  end

  # To the donor, after "Drop-off myself" is confirmed
  def drop_off_confirmation
    @user = params[:user]
    @drop_off = params[:drop_off]
    mail(to: @user.email, subject: "Your bundle. drop-off is confirmed")
  end

  # To the charity, one email per donation (a donation = the items for one charity)
  def charity_notification
    @donation = params[:donation]
    @recipient = @donation.recipient
    mail(to: CHARITY_INBOX, subject: "New donation for #{@recipient.title}")
  end
end
