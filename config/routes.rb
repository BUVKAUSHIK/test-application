Rails.application.routes.draw do
  root "brands#new"

  resources :brands do
    resources :personas, only: [:new, :create]
    resources :topics, only: [:new, :create]
    resources :simulations, only: [:create, :show]
    resources :recommendations, only: [:index, :update]
    resources :brand_urls, only: [:create, :destroy] do
      member do
        post :recrawl
      end
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
