##
# Worker to generate sitemap.xml
class GenerateSitemap
  include Sidekiq::Worker

  def perform
    unless ENV['TRANSIENT'] == 'true'
      SitemapGenerator::Interpreter.run
      # need to ping search engine
    end
  end
end
