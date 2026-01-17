Rails.application.routes.draw do
  patch "ui_preferences" => "ui_preferences#update", as: :ui_preferences

  # Sound configuration admin
  resources :sounds, only: [ :index, :update ] do
    member do
      post :reset
    end
    collection do
      post :save_defaults
    end
  end
  get "sounds/config" => "sounds#sound_config", as: :sounds_config

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  root "home#index"

  get "sign_up" => "users#new"
  post "sign_up" => "users#create"

  get "sign_in" => "sessions#new"
  post "sign_in" => "sessions#create"
  delete "sign_out" => "sessions#destroy"

  resources :games, only: %i[index create show], param: :share_hash do
    member do
      post :join
      post :resign
      get :legal_moves
      get :export
    end

    resources :moves, only: %i[create]

    resources :fork_requests, only: %i[create] do
      member do
        post :accept
        post :decline
      end
    end
  end

  # Styleguide
  get "styleguide/colors" => "styleguide#colors"

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
