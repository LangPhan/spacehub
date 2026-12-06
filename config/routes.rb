require "sidekiq/web"

Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "users/registrations" }

  root "home#index"

  resources :spaces, only: %i[index show], param: :slug do
    resources :reviews, only: %i[create destroy]
  end

  resources :bookings, only: %i[index show create] do
    member do
      patch :cancel
      get :checkout
      post :simulate_payment
      get :payment_success
    end
  end

  get "sitemap.xml" => "sitemaps#index", as: :sitemap, defaults: { format: :xml }

  namespace :host do
    get "dashboard" => "dashboard#show"
    resources :spaces, param: :slug
    resources :bookings, only: %i[index update]
  end

  namespace :admin do
    get "dashboard" => "dashboard#show"
    resources :users, only: %i[index update]
    resources :spaces, only: %i[index update]
  end

  authenticate :user, ->(u) { u.admin? } do
    mount Sidekiq::Web => "/admin/sidekiq"
  end

  namespace :webhooks do
    post "stripe", to: "stripe#create"
  end

  namespace :api do
    namespace :v1 do
      get "health" => "health#show"
      resources :spaces, only: %i[index show], param: :slug do
        member do
          post :price_preview
        end
      end
      resources :bookings, only: %i[index create] do
        member do
          patch :cancel
        end
      end
    end
  end
end
