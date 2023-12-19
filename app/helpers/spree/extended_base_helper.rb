module Spree
  module ExtendedBaseHelper
    include Spree::BaseHelper

    # Human readable list of variant options
    def variant_options(v)
      v.options_text
    end

    ##
    # Overriding spree_core-4.4.0/app/helpers/spree/base_helper.rb
    # This extracts any links from the Spree::Shipment#tracking field and shows them as a hyperlink
    # along with non-link tracking.
    def link_to_tracking(shipment, options = {})
      return unless shipment.tracking || shipment.shipping_method

      if shipment.tracking
        links = shipment.tracking.split('|').map do |t|
          uri = URI.parse(t)
          valid_url = uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS) rescue nil

          link_to_if(valid_url, h(t), h(t), options)
        end

        links.join('<br>').html_safe
      elsif shipment.tracking_url
        link_to(shipment.tracking, shipment.tracking_url, options)
      end
    end
  end
end
