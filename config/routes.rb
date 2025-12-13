Rails.application.routes.draw do
  devise_for :users, skip: [ :confirmations, :passwords ]
  get "pages/faq"
  resources :reviews

  get "up" => "rails/health#show", as: :rails_health_check

  root "pages#landing"

  resources :animes do
    collection do
      get :genre
    end
    resource :watchlist, only: [ :create, :destroy ]
    resource :favorite, only: [ :create, :destroy ]
  end

  get "home", to: "pages#home"
  get "faq", to: "pages#faq"
end
