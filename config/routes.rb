Rails.application.routes.draw do
  resources :items, only: [:index, :create, :update, :destroy] do
    # PATCH /items/:id/remove_from_match : takes one item off the Match page.
    # member, because it needs the id of one item.
    member do
      patch :remove_from_match
    end
    # PATCH /items/remove_all_from_match : takes all the items of one charity card
    # off the Match page. collection, because it works on several items (no id in the URL).
    collection do
      patch :remove_all_from_match
    end
  end
  devise_for :users
  root to: "pages#home"
  resources :donations, only: [:index, :show, :new, :create]
  # GET /drop_offs/new : the page that lists the charities for a drop-off.
  # POST /drop_offs : confirms the drop-off.
  # GET /drop_offs/:id : the Confirm page of one drop-off.
  resources :drop_offs, only: [:show, :new, :create] do
    # PATCH /drop_offs/:id/cancel and /drop_offs/:id/recover_items
    # member, because they need the id of one drop-off (same as pickups).
    member do
      patch :cancel
      patch :recover_items
    end
  end
  # GET /recipients/new : the charity profile form.
  # POST /recipients : saves the charity profile.
  # GET /recipients/:id : shows one charity profile and its approval status.
  # GET /recipients : admin page with the charities waiting for approval.
  # PATCH /recipients/:id : the admin approves one charity.
  resources :recipients, only: [:index, :show, :new, :create, :update]
  resources :drivers, only: [ :index, :show, :new, :create ]
  resources :pickups, only: [ :index, :show, :new, :create, :edit, :update ] do
    # PATCH /pickups/:id/cancel and /pickups/:id/recover_items.
    # member, because they need the id of one pickup.
    member do
      patch :cancel
      patch :recover_items
    end
  end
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
