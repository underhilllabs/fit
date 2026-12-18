Rails.application.routes.draw do
  namespace :api, defaults: { format: :json } do
    resource :session, only: %i[ create destroy ]
    resources :activities, only: %i[ index create update destroy ]
  end

  # Authentication (Rails 8 built-in) + self-service sign-up.
  resource :session
  resource :registration, only: %i[ new create ]
  resources :passwords, param: :token
  resource :settings, only: %i[ edit update ]

  # Calendar overview (month/week via query params).
  resource :calendar, only: :show

  # Fitness logging + configurable, color-coded activity types.
  resources :activities
  resources :activity_types

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "calendars#show"
end
