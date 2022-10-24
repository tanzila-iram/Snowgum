require 'active_support/cache'

module Spree
  module V2
    module Storefront
      class BaseSerializer < ::Spree::Api::V2::BaseSerializer
        ActiveStorage::Current.host = ENV['APP_SELF_URL']

        # Prevent OptionValue results being cached in API response. This enables fresh image URLs to
        # be retrieved, rather than expired URLs
        cache_options store: nil
      end
    end
  end
end
