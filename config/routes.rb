
Rails.application.routes.draw do
  get "signup", to: "registrations#new", as: :new_registration
  post "registrations", to: "registrations#create", as: :registrations

  resource :session
  resources :passwords, param: :token

  root "home#top"

  get "guest", to: "home#guest", as: :guest

  get "recommendations", to: "recommendations#show",
                         as: :recommendations

  resources :favorites, only: [:index, :create, :destroy]

  get "up" => "rails/health#show",
      as: :rails_health_check
end
