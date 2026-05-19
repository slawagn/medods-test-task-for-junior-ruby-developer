Rails.application.routes.draw do
  if Rails.env.development?
    mount Rswag::Ui::Engine => "/api-docs"
    mount Rswag::Api::Engine => "/api-docs"
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  root "tasks#index"

  resources "tasks", only: %i[index show create update destroy] do
    member do
      post "assign_tag"
      delete "unassign_tag"

      resources "instances", only: %i[update],
        controller: "task_instances",
        param: :date
    end
  end

  resources "tags", only: %i[index]

  get "/schedule", to: "schedule#index"

  namespace "admin" do
    resources "tags", only: %i[] do
      collection do
        delete "prune_orphans"
      end
    end
  end
end
