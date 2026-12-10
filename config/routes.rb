Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  root "pages#services"
  get "tvorba-webu" => "pages#process_page", as: :tvorba_webu

  get "ochrana-osobnich-udaju" => "pages#privacy", as: :ochrana_udaju

  get "kontakt" => "contacts#new", as: :kontakt
  post "kontakt" => "contacts#create"
  get "kontakt/odeslano" => "contacts#sent", as: :kontakt_odeslano

  get "sitemap.xml" => "sitemaps#show", defaults: { format: :xml }, as: :sitemap
end
