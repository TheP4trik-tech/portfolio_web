# Sends contact form emails through Resend without losing an enquiry when Resend says "not now".
#
# There is no database table for enquiries, so this job is the only copy until the email
# is sent. It must therefore wait and retry instead of giving up:
#
# - 429 (free plan daily/monthly quota, or too many requests per second): wait as long as
#   Resend asks (`retry-after`), otherwise 1 hour, for up to ~2 days.
# - 5xx (Resend is down): retry with growing pauses (about 3 hours in total).
# - 400/401/404/422 (wrong API key, unverified sender domain…): retrying will not help,
#   so the job fails straight away. Solid Queue keeps failed jobs, so nothing is lost and
#   the job can be retried after the setup is fixed.
class ContactDeliveryJob < ActionMailer::MailDeliveryJob
  # The arguments are the customer's name, e-mail, phone and message: keep them out of the logs.
  self.log_arguments = false

  RATE_LIMIT_ATTEMPTS = 48
  RATE_LIMIT_FALLBACK_WAIT = 1.hour

  # Handlers are matched from the bottom up, so the specific cases below win over this one.
  retry_on Resend::Error::ServerError, wait: :polynomially_longer, attempts: 10

  rescue_from Resend::Error::InvalidRequestError, Resend::Error::NotFoundError do |error|
    raise error
  end

  rescue_from Resend::Error::RateLimitExceededError do |error|
    raise error if executions >= RATE_LIMIT_ATTEMPTS

    wait = error.retry_after.to_i.positive? ? error.retry_after.seconds : RATE_LIMIT_FALLBACK_WAIT
    retry_job wait: wait, error: error
  end
end
