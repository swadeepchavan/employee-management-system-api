Rails.application.routes.draw do
  post "/login", to: "authentication#login"
  get "/me", to: "authentication#me"

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
  namespace :api do
    namespace :v1 do
      resources :employees, only: [ :index, :show, :create, :update ] do
        member do
          patch :deactivate
          patch :activate
        end
      end
    end
  end

  resources :users, only: [ :create ]
end
