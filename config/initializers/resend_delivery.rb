require 'resend'

class ResendDelivery
  def initialize(settings)
    @settings = settings
  end

  def deliver!(mail)
    Resend.api_key = ENV["RESEND_API_KEY"]

    params = {
      from: mail.from.first,
      to: mail.to,
      subject: mail.subject,
      html: mail.html_part&.body&.decoded || mail.body.decoded
    }

    Resend::Emails.send(params)
  end
end

ActionMailer::Base.add_delivery_method :resend, ResendDelivery
