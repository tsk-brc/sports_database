Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get 'up' => 'rails/health#show', as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root 'home#index'

  # API routes
  namespace :api do
    get 'baseball', to: 'baseball#index'
    get 'basketball', to: 'basketball#index'
    get 'football', to: 'football#index'
    get 'tennis', to: 'tennis#index'
    resources :players, only: [ :show, :index ] do
      collection do
        get 'related/:identifier', to: 'players#related'
      end
    end

    # Tennis scraper routes
    post 'tennis_scraper/scrape_wta_rankings', to: 'tennis_scraper#scrape_wta_rankings'
    post 'tennis_scraper/scrape_atp_rankings', to: 'tennis_scraper#scrape_atp_rankings'
    get 'tennis_scraper/status', to: 'tennis_scraper#scrape_status'
  end
end
