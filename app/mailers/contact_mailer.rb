class ContactMailer < ApplicationMailer
  RECIPIENT = "patrik.smuda@seznam.cz".freeze

  # Retries when Resend hits its sending limit or is down, see the job for details.
  self.delivery_job = ContactDeliveryJob

  # Sends a new enquiry from the website to the owner. Replying goes straight to the customer.
  def new_request
    @request = params[:contact_request].symbolize_keys

    mail(
      to: RECIPIENT,
      reply_to: @request[:email],
      subject: "Nová poptávka z webu: #{@request[:name]}"
    )
  end
end
