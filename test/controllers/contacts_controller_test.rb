require "test_helper"

class ContactsControllerTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  def valid_params
    { contact_request: { name: "Jana", email: "jana@example.cz", phone: "", message: "Chci jednoduchý web s kontaktem.", website: "" } }
  end

  test "shows the form" do
    get kontakt_path
    assert_response :success
    assert_select "h1", /Návrh je zdarma/
    assert_select "form input[name='contact_request[email]']"
  end

  test "valid enquiry sends an email and redirects" do
    assert_enqueued_email_with ContactMailer, :new_request, params: { contact_request: { name: "Jana", email: "jana@example.cz", phone: "", message: "Chci jednoduchý web s kontaktem." } } do
      post kontakt_path, params: valid_params
    end
    assert_redirected_to kontakt_odeslano_path
    follow_redirect!
    assert_select "h1", /Děkuji/
  end

  test "invalid enquiry re-renders the form with Czech errors" do
    assert_no_enqueued_emails do
      post kontakt_path, params: { contact_request: { name: "", email: "x", message: "" } }
    end
    assert_response :unprocessable_entity
    assert_select ".field__error", text: "Napište prosím své jméno."
  end

  test "honeypot silently drops spam" do
    assert_no_enqueued_emails do
      post kontakt_path, params: { contact_request: valid_params[:contact_request].merge(website: "spam") }
    end
    assert_redirected_to kontakt_odeslano_path
  end
end
