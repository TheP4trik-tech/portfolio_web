class SitemapsController < ApplicationController
  PAGES = %w[/ /tvorba-webu /kontakt].freeze

  def show
    @pages = PAGES
    expires_in 1.day, public: true
  end
end
