require "test_helper"

class ContactMailerTest < ActionMailer::TestCase
  test "new_request goes to the owner with reply-to set to the customer" do
    data = { name: "Jana Nováková", email: "jana@example.cz", phone: "", message: "Chci web pro kadeřnictví." }
    mail = ContactMailer.with(contact_request: data).new_request

    assert_equal [ "patrik.smuda@seznam.cz" ], mail.to
    assert_equal [ "jana@example.cz" ], mail.reply_to
    assert_equal "Nová poptávka z webu: Jana Nováková", mail.subject
    assert_match "Chci web pro kadeřnictví.", mail.text_part.body.decoded
    assert_match "neuveden", mail.text_part.body.decoded
    assert_match "Jana Nováková", mail.html_part.body.decoded
  end
end
