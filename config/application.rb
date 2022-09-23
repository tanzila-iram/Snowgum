require_relative 'boot'

require 'rails/all'

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module SpreeStarter
  class Application < Rails::Application
    config.to_prepare do
      # Load application's model / class decorators
      Dir.glob(File.join(File.dirname(__FILE__), '../app/**/*_decorator*.rb')) do |c|
        Rails.configuration.cache_classes ? require(c) : load(c)
      end

      # Load application's view overrides
      Dir.glob(File.join(File.dirname(__FILE__), '../app/overrides/*.rb')) do |c|
        Rails.configuration.cache_classes ? require(c) : load(c)
      end
    end
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 6.1

    # Settings in config/environments/* take precedence over those specified here.
    # Application configuration can go into files in config/initializers
    # -- all .rb files in that directory are automatically loaded after loading
    # the framework and any gems in your application.

        # Set Time.zone default to the specified zone and make Active Record auto-convert to this zone.
    # Run "rake -D time" for a list of tasks for finding time zone names. Default is UTC.
    config.time_zone = 'Melbourne'

    # The default locale is :en and all translations from config/locales/*.rb,yml are auto loaded.
    # config.i18n.load_path += Dir[Rails.root.join('my', 'locales', '*.{rb,yml}').to_s]
    config.i18n.default_locale = :en

    # use Sidekiq for ActiveJob
    config.active_job.queue_adapter = :sidekiq

    # adds support for Services
    config.autoload_paths += %W(#{config.root}/services #{config.root}/app/services/concerns)

    if Rails.env.production?
      # CloudFlare middleware for proper visitors IP addresses
      require "#{Rails.root}/lib/cloud_flare_middleware"
      config.middleware.insert_before(0, Rack::CloudFlareMiddleware)
    end

    config.autoloader = :classic

    # If needed, this can be uncommented for migration
    # config.active_record.yaml_column_permitted_classes = [BigDecimal, Symbol]

    # TODO: Temporarily turn off. May need to update redis-rails in MVI production gem
    config.active_record.cache_versioning = false

    if ENV['TRANSIENT'] == 'true'
      config.middleware.insert_before 0, Rack::Cors do
        allow do
          origins 'admin.snowgum-uat.oz.to', /.*/
          resource '*', headers: :any, methods: :any
        end
      end
    else
      # FIXME need to deal with IP for deploys being able to view the system
      config.middleware.insert_before 0, Rack::Cors do
        allow do
          # Change to prod URL when we have one
          origins 'admin.snowgum-uat.oz.to', /.*/
          resource '*', headers: :any, methods: :any
        end
      end
    end
  end
end
