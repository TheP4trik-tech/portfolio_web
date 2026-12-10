require "test_helper"

class ContactRequestTest < ActiveSupport::TestCase
  def valid_attrs
    { name: "Jana Nováková", email: "jana@example.cz", phone: "+420 777 123 456", message: "Chci web pro svoje kadeřnictví." }
  end

  test "valid with all fields" do
    assert ContactRequest.new(valid_attrs).valid?
  end

  test "phone is optional" do
    assert ContactRequest.new(valid_attrs.merge(phone: "")).valid?
  end

  test "requires name, email and message" do
    request = ContactRequest.new
    assert_not request.valid?
    assert_includes request.errors[:name], "Napište prosím své jméno."
    assert request.errors[:email].any?
    assert request.errors[:message].any?
  end

  test "rejects invalid email" do
    request = ContactRequest.new(valid_attrs.merge(email: "neni-email"))
    assert_not request.valid?
    assert_includes request.errors[:email], "Tohle nevypadá jako platný e-mail."
  end

  test "rejects too short message" do
    assert_not ContactRequest.new(valid_attrs.merge(message: "ahoj")).valid?
  end

  test "rejects letters in phone" do
    assert_not ContactRequest.new(valid_attrs.merge(phone: "zavolejte mi")).valid?
  end

  test "normalizes email and whitespace" do
    request = ContactRequest.new(valid_attrs.merge(email: "  Jana@Example.CZ ", name: "  Jana  "))
    assert_equal "jana@example.cz", request.email
    assert_equal "Jana", request.name
  end

  test "honeypot marks spam" do
    assert ContactRequest.new(valid_attrs.merge(website: "http://spam.example")).spam?
    assert_not ContactRequest.new(valid_attrs).spam?
  end
end
