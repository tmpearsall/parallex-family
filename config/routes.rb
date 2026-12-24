Rails.application.routes.draw do
  # No open sign-up and no "forgot password" email: people join a family by invitation.
  devise_for :users, skip: [ :registrations, :passwords ]
  devise_scope :user do
    get   "set_password/:token" => "set_passwords#edit",   as: :set_password
    patch "set_password/:token" => "set_passwords#update"
  end

  resource :account, only: [ :edit, :update ]

  # An invitation link (public, one-time).
  get  "invite/:token"          => "invitations#show",     as: :invitation
  post "invite/:token/accept"   => "invitations#accept",   as: :accept_invitation
  post "invite/:token/register" => "invitations#register", as: :register_invitation

  # Support: create families, password links. Sees no family's data. Multi-tenant mode only.
  unless Instance.dedicated?
    get "pricing" => "pricing#show", as: :pricing
    namespace :platform do
      resources :families, only: [ :index, :create ]
      post "password_link" => "users#link", as: :password_link
    end
  end

  # Everything inside one family. The family is looked up through the signed-in user's memberships. In a dedicated
  # instance the prefix is optional and defaults to that one family, so addresses are just "/people", "/tree", ...
  # (a URL whose family equals the default is generated without the prefix).
  family_scope = Instance.dedicated? ? { path: "(/f/:family)", defaults: { family: Instance.family_slug } } : { path: "/f/:family" }
  scope family_scope[:path], **family_scope.slice(:defaults) do
    get "/" => "home#show", as: :family_home
    get  "welcome" => "welcomes#show", as: :welcome
    post "welcome" => "welcomes#create"
    get "tree" => "trees#show", as: :tree

    get  "people/export"         => "people_csv#export",  as: :export_people
    get  "people/import"         => "people_csv#new",     as: :import_people
    post "people/import/preview" => "people_csv#preview", as: :preview_import_people
    post "people/import"         => "people_csv#create"

    resources :people do
      resources :relationships, only: :create
      post :claim, on: :member
    end
    resources :relationships, only: [ :update, :destroy ]
    resources :households, except: :destroy do
      post :add_people, on: :member
    end
    get "admin" => "admin#show", as: :admin
    get "needs_a_call" => "needs_calls#show", as: :needs_a_call
    resource :slack, only: [ :show, :update, :destroy ], controller: "slack_integrations" do
      post :test
    end
    get "help" => "help#show", as: :help
    get "directory" => "directory#show", as: :directory
    patch "my_reminders" => "directory#reminders", as: :my_reminders

    get "calendar" => "calendar#index", as: :calendar
    post "calendar/reset_link" => "calendar#reset_link", as: :calendar_reset_link
    resources :events do
      member { patch :skip; patch :unskip }
    end

    resources :reunions, except: :destroy do
      resources :date_options, only: [ :create, :destroy ] do
        post :vote, on: :member
      end
      resources :rsvps, only: :create
      resources :tasks, only: [ :create, :destroy ] do
        member { patch :claim; patch :unclaim; patch :toggle }
      end
    end

    patch "settings" => "settings#update", as: :settings
    get   "appearance" => "appearances#edit", as: :appearance
    patch "appearance" => "appearances#update"
    get   "brand/:kind" => "brand#show", as: :brand

    resources :announcements, only: [ :index, :new, :create ]

    resources :surveys do
      member { post :close; post :reopen }
      resource :send, only: [ :new, :create ], controller: "survey_sends"
      post "questions/:question_id/date_options" => "survey_date_options#create", as: :question_date_options
    end

    post "members/test_email" => "members#test_email", as: :test_email
    resources :members, only: [ :index, :create, :update, :destroy ] do
      delete :revoke, on: :member
      post :resend, on: :member
      post :make_owner, on: :member
    end

    get    "forum"             => "board#index",   as: :board
    post   "forum"             => "board#create"
    get    "forum/:id"         => "board#show",    as: :board_topic
    post   "forum/:id/replies" => "board#reply",   as: :board_replies
    delete "forum/:id"         => "board#destroy", as: :board_post
    patch  "forum/:id/pin"     => "board#pin",     as: :board_pin
    # The forum used to be called the board; keep old links working.
    get "board",     to: redirect { |params, _| Instance.dedicated? ? "/forum" : "/f/#{params[:family]}/forum" }
    get "board/:id", to: redirect { |params, _| Instance.dedicated? ? "/forum/#{params[:id]}" : "/f/#{params[:family]}/forum/#{params[:id]}" }
  end

  # The mail service reports delivered / bounced / complained here (signed requests only).
  post "webhooks/resend" => "webhooks#resend", as: :resend_webhook

  # A survey's personal link and its opt-out (public, token only).
  get   "s/:token"      => "survey_responses#show",   as: :survey_answer,  constraints: { token: /[\w-]+/ }
  patch "s/:token"      => "survey_responses#update", constraints: { token: /[\w-]+/ }
  get   "s/:token/stop" => "survey_stops#show",       as: :survey_stop,    constraints: { token: /[\w-]+/ }
  post  "s/:token/stop" => "survey_stops#create",     constraints: { token: /[\w-]+/ }

  # Stop reminder emails (public, token only).
  get  "unsubscribe/:token" => "unsubscribes#show",   as: :unsubscribe, constraints: { token: /[\w-]+/ }
  post "unsubscribe/:token" => "unsubscribes#create", constraints: { token: /[\w-]+/ }

  # Subscription feed for calendar apps (they cannot sign in): the secret token is the credential.
  get "calendar/:token" => "calendar_feeds#show", as: :calendar_feed, constraints: { token: /[\w-]+/ }, defaults: { format: "ics" }

  root "families#index"

  get "up" => "rails/health#show", as: :rails_health_check
end
