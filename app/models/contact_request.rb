# An enquiry from the contact form. Not stored in the database, only emailed.
class ContactRequest
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :name, :string
  attribute :email, :string
  attribute :phone, :string
  attribute :message, :string
  attribute :website, :string # honeypot: hidden from people, bots fill it in

  # Trim whitespace (ActiveModel has no `normalizes`, so do it in the setters).
  %i[name phone message].each do |attr|
    define_method(:"#{attr}=") { |value| super(value.is_a?(String) ? value.strip : value) }
  end

  def email=(value)
    super(value.is_a?(String) ? value.strip.downcase : value)
  end

  validates :name, presence: true, length: { maximum: 100 }
  validates :email, presence: true, length: { maximum: 200 },
                    format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }
  validates :phone, length: { maximum: 30 },
                    format: { with: /\A[+\d\s()\-]*\z/, allow_blank: true }
  validates :message, presence: true, length: { minimum: 10, maximum: 5000 }

  def spam?
    website.present?
  end

  # Plain hash for the mailer job (ActiveJob can't serialize this object).
  def to_h
    { name:, email:, phone:, message: }
  end
end
