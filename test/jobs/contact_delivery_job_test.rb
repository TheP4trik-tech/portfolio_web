require "test_helper"

class ContactDeliveryJobTest < ActiveJob::TestCase
  # A delivery method that fails like the Resend API would.
  class FailingDelivery
    cattr_accessor :error

    def initialize(*) = nil
    def deliver!(_mail) = raise(error)
  end

  setup do
    ActionMailer::Base.add_delivery_method :failing, FailingDelivery
    @original_method = ContactMailer.delivery_method
    ContactMailer.delivery_method = :failing
  end

  teardown { ContactMailer.delivery_method = @original_method }

  def deliver
    data = { name: "Jana", email: "jana@example.cz", phone: "", message: "Chci web pro kadeřnictví." }
    ContactMailer.with(contact_request: data).new_request.deliver_later
  end

  test "contact mailer uses the retrying job" do
    assert_enqueued_with(job: ContactDeliveryJob) { deliver }
  end

  test "daily quota exceeded: retries after the time Resend asks for" do
    FailingDelivery.error = Resend::Error::RateLimitExceededError.new("Daily quota exceeded", 429, { "retry-after" => "7200" })
    deliver

    freeze_time do
      perform_enqueued_jobs(only: ContactDeliveryJob)
      job = enqueued_jobs.last
      assert_equal "ContactDeliveryJob", job[:job].name
      assert_in_delta 2.hours.from_now.to_f, job[:at], 1
    end
  end

  test "rate limit without retry-after: retries in an hour" do
    FailingDelivery.error = Resend::Error::RateLimitExceededError.new("Too many requests", 429, {})
    deliver

    freeze_time do
      perform_enqueued_jobs(only: ContactDeliveryJob)
      assert_in_delta 1.hour.from_now.to_f, enqueued_jobs.last[:at], 1
    end
  end

  test "Resend outage: retries later" do
    FailingDelivery.error = Resend::Error::InternalServerError.new("Internal error", 500)
    deliver
    perform_enqueued_jobs(only: ContactDeliveryJob)
    assert_equal 1, enqueued_jobs.count { |j| j[:job] == ContactDeliveryJob }
  end

  test "bad API key or unverified domain: fails at once instead of retrying" do
    FailingDelivery.error = Resend::Error::InvalidRequestError.new("Invalid API key", 401)
    deliver

    assert_raises(Resend::Error::InvalidRequestError) { perform_enqueued_jobs(only: ContactDeliveryJob) }
    assert_empty enqueued_jobs.select { |j| j[:job] == ContactDeliveryJob }
  end
end
