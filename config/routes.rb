Rails.application.routes.draw do
  # Meta WhatsApp Business Cloud API Webhooks (locale-independent)
  namespace :webhooks do
    get  "whatsapp", to: "whatsapp#verify"
    post "whatsapp", to: "whatsapp#receive"
  end

  # Private Admin WhatsApp Inbox (HTTP Basic Auth protected, noindex)
  namespace :admin do
    get  "whatsapp", to: "whatsapp#index"
    post "whatsapp/reply", to: "whatsapp#reply"
  end

  scope "(:locale)", locale: /#{I18n.available_locales.join("|")}/ do
    root "pages#home"
    get "about", to: "pages#about"
    get "projects", to: "pages#projects"
    get "services", to: "pages#services"
    get "contact", to: "pages#contact"
    post "contact", to: "pages#create_message", as: :create_message
    get "privacy", to: "pages#privacy"

    # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

    # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
    # Can be used by load balancers and uptime monitors to verify that the app is live.
    get "up" => "rails/health#show", as: :rails_health_check

    # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
    # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
    # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

    # Defines the root path route ("/")
    # root "posts#index"
  end
end
