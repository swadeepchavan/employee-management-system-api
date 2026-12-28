Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      post "login", to: "authentication#login"
      get "me", to: "authentication#me"

      resources :employees, only: [ :index, :show, :create, :update ] do
        collection do
          get :hierarchy
        end

        member do
          patch :deactivate
          patch :activate
          get :team_members
        end
      end

       resources :leave_requests, only: [ :index, :show, :create ] do
        member do
          patch :approve
          patch :reject
        end
      end
    end
  end
end
