Rails.application.routes.draw do
  require 'sidekiq/web'
  require 'sidekiq-scheduler/web'

  mount Spree::Core::Engine, at: '/'
  mount MviDeployment::Engine => '/deployment' if Rails.env.production?

  devise_scope :spree_user do
    get '/login', to: 'spree/user_sessions#new'
  end

  authenticate :spree_user, lambda { |u| u.has_spree_role?('admin') } do
    mount Sidekiq::Web => '/sidekiq'
  end

  Spree::Core::Engine.routes.draw do
    namespace :admin do
      post 'orders/:id/generate_ftp_file/', to: 'orders#generate_ftp_file', as: 'generate_order_ftp_file'
      post 'orders/ship_orders/', to: 'orders#ship_orders', as: 'ship_orders'
    end
  end

  Spree::Core::Engine.routes.append do
    namespace :api, defaults: { format: 'json' } do
      namespace :v2 do
        namespace :storefront do
          resources :checkout do
            get :client_token, on: :collection
            post :recaptcha_verify, on: :collection
          end
        end
      end
    end
  end

  post '/tinymce_assets' => 'tinymce_assets#create'
end
