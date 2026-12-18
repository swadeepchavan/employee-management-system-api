Rails.application.routes.draw do
  post "/login", to: "authentication#login"
  get "/me", to: "authentication#me"

  resources :users, only: [:create]
end
