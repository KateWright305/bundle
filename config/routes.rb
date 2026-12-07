Rails.application.routes.draw do
  resources :items do
    # PATCH /items/remove_all_from_match : takes several items off the Match page
    # at once (no item id in the URL). The items are not deleted.
    collection do
      patch :remove_all_from_match
    end
  end
  resources :recipients
  resources :categories
  devise_for :users
  root to: "pages#home"
  resources :donations, only: [:index, :show, :new, :create]
  resources :drivers, only: [ :index, :show, :new, :create ]
  resources :pickups, only: [ :index, :show, :new, :create ]
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"

end
