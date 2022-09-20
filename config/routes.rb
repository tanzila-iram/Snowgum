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
end
