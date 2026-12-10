class ApplicationMailer < ActionMailer::Base
  # Until webovna.eu is verified in Resend, Resend only allows its test sender.
  # After verifying, set `resend.from` in credentials, e.g. "Webovna <formular@webovna.eu>".
  default from: -> { Rails.application.credentials.dig(:resend, :from) || "Webovna <onboarding@resend.dev>" }
  layout "mailer"
end
