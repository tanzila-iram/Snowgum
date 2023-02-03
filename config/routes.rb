Rails.application.routes.draw do
  # Spree routes
  mount Spree::Core::Engine, at: '/'
  mount MviDeployment::Engine => '/deployment' if Rails.env.production?

  devise_scope :spree_user do
    get '/login', to: 'spree/user_sessions#new'
  end

  # sidekiq web UI
  require 'sidekiq/web'
  Sidekiq::Web.use Rack::Auth::Basic do |username, password|
    username == Rails.application.secrets.sidekiq_username &&
      password == Rails.application.secrets.sidekiq_password
  end

  mount Sidekiq::Web, at: '/sidekiq'

  post '/tinymce_assets' => 'tinymce_assets#create'

  Spree::Core::Engine.routes.draw do
    namespace :admin do
      post 'orders/:id/generate_ftp_file/', to: 'orders#generate_ftp_file', as: 'generate_order_ftp_file'
      post 'orders/ship_orders/', to: 'orders#ship_orders', as: 'ship_orders'
    end
  end
end
