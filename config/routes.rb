Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      post "login", to: "authentication#login"
      get "me", to: "authentication#me"

      resources :employees, only: [ :index, :show, :create, :update ] do
        member do
          patch :deactivate
          patch :activate
          patch :assign_department
        end
      end

      resources :departments, only: [ :index, :show, :create, :update ] do
        member do
          patch :deactivate
          patch :activate
          get :employees
        end
      end
    end
  end
end
