Sidekiq.configure_server do |config|
  # Adds the GELF logger as middleware in Sidekiq in order
  # to include important logging information.
  # These arguments are passed through to gelf-rb.
  if Rails.env.production? && ENV['GRAYLOG_URL'].present?
    Sidekiq::Logging::GELF.hook!(ENV['GRAYLOG_URL'], 12201, 'WAN', { host: ENV['APP_SELF_URL'],
      level: GELF::WARN })
  end
end
