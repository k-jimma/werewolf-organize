Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Defines the root path route ("/")
  root "boards#show"

  resource :board, only: [ :show ] do
    patch :day, to: "boards#update_day"
    patch :rules, to: "boards#update_rules"
    patch :my_role, to: "my_role_settings#update"
    get :view, to: "board_views#show"
    get "view/content", to: "board_views#content", as: :view_content
    get "view/layout", to: "board_view_layouts#show"
    patch "view/layout", to: "board_view_layouts#update"
    post :reset, to: "boards#reset"

    resources :layouts, only: [ :index, :show ]
    resources :players, only: [ :create, :destroy ] do
      collection do
        post :bulk
        delete :reset
      end
    end
    resources :days, only: [ :create ]
    resources :events, only: [ :create ]
    resources :claims, only: [ :create, :update ]
    resources :judge_results, only: [ :create ]
    resources :role_settings, only: [ :create, :update, :destroy ]
    resources :role_definitions, only: [ :create, :destroy ]
    resource :note, only: [ :update ]
  end

  get "/v/:token", to: "views#show", as: :view
  get "/v/:token/edit", to: "views#edit", as: :edit_view
end
