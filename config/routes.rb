
Rails.application.routes.draw do
  get "signup", to: "registrations#new", as: :new_registration
  post "registrations", to: "registrations#create", as: :registrations
  resource :session
  resources :passwords, param: :token
  root "home#top"

  get "recommendations", to: "recommendations#show",
                         as: :recommendations

  get "up" => "rails/health#show",
      as: :rails_health_check
end
