Rails.application.routes.draw do
  devise_for :users
  get "pages/faq"
  resources :reviews

  # Mount letter_opener_web in development to preview emails
  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?

  get "up" => "rails/health#show", as: :rails_health_check

  root "pages#landing"

  resources :animes do
    collection do
      get :genre
      get :search
    end
    resource :watchlist, only: [:create, :destroy]
    resource :favorite, only: [:create, :destroy]
  end

  get 'home', to: 'pages#home'
  get 'faq', to: 'pages#faq'
end
