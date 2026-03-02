Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  get "ping" => "health#ping"

  namespace :dashboard do
    resources :research_queries, only: [ :index, :new, :create, :show ] do
      resource :analysis, only: [ :show ]
    end
    resources :groups, only: [ :show ]
    resources :reports, only: [ :index, :show ]
  end

  root "dashboard/research_queries#index"

  namespace :api do
    namespace :v1 do
      # Users
      get "users/lookup/:username", to: "users#lookup"
      get "users/:id/profile", to: "users#profile"
      get "users/:id/compact", to: "users#compact"
      get "users/:id/activity/hourly", to: "users#activity_hourly"
      get "users/:id/activity/weekly", to: "users#activity_weekly"
      get "users/:id/activity/total", to: "users#activity_total"
      get "users/:id/language", to: "users#language"
      get "users/:id/gender", to: "users#gender"
      get "users/:id/locations", to: "users#locations"
      get "users/:id/report", to: "users#report"

      # Groups
      get "groups/:id", to: "groups#show"
      get "groups/:id/members", to: "groups#members"
      get "groups/:id/messages", to: "groups#messages"

      # AI Analytics
      get "analytics/:subject/:subject_id", to: "analytics#ai_analytics"
      get "analytics/custom/:subject/:subject_id", to: "analytics#custom_report"
      get "analytics/:subject/similarity/:id1/:id2", to: "analytics#cosine_similarity"

      # Search
      get "search/users", to: "search#users"
      get "search/text", to: "search#text"
      get "search/raw/:subject", to: "search#raw"

      # Reports
      resources :reports, only: [ :create ]
    end
  end
end
