class ContactsController < ApplicationController
  rate_limit to: 5, within: 10.minutes, only: :create,
             with: -> { redirect_to kontakt_path, alert: "Odeslali jste příliš mnoho zpráv. Zkuste to prosím za pár minut." }

  def new
    @contact_request = ContactRequest.new
  end

  def create
    @contact_request = ContactRequest.new(contact_params)

    # Spam bots fill in the hidden field. Pretend success and send nothing.
    return redirect_to(kontakt_odeslano_path) if @contact_request.spam?

    if @contact_request.valid?
      ContactMailer.with(contact_request: @contact_request.to_h).new_request.deliver_later
      redirect_to kontakt_odeslano_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  def sent
  end

  private
    def contact_params
      params.expect(contact_request: [ :name, :email, :phone, :message, :website ])
    end
end
