##
# Worker to generate sitemap.xml
class GenerateSitemap
  include Sidekiq::Worker

  def perform
    SitemapGenerator::Interpreter.run
    # need to ping search engine
  end
end
