Rails.application.routes.draw do
  root "students#index"

  resources :students
  resources :races do
    member do
      get :record_results
      patch :save_results
      patch :make_ready
      patch :finish
    end
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
end
