
Rails.application.routes.draw do
  root "home#top"

  get "recommendations", to: "recommendations#show",
                         as: :recommendations

  get "up" => "rails/health#show",
      as: :rails_health_check
end
