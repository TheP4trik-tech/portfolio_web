class ApplicationMailer < ActionMailer::Base
  # Until webovat.cz is verified in Resend, Resend only allows its test sender.
  # After verifying, set `resend.from` in credentials, e.g. "Webovat <formular@webovat.cz>".
  default from: -> { Rails.application.credentials.dig(:resend, :from) || "Webovat <onboarding@resend.dev>" }
  layout "mailer"
end
