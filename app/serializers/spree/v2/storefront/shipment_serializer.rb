module Spree
  module V2
    module Storefront
      class ShipmentSerializer < BaseSerializer
        set_type :shipment

        attributes :number, :final_price, :display_final_price,
                   :state, :shipped_at, :tracking_url, :public_metadata

        attribute :free do |shipment|
          shipment.free?
        end

        # Overriding #shipping_rates to return front end visible only
        has_many :shipping_rates do |shipment|
          shipment.shipping_rates.joins(:shipping_method).
            where(shipping_method: { display_on: ['both', 'front_end'] })
        end

        has_one :selected_shipping_rate, serializer: :shipping_rate

        belongs_to :stock_location
      end
    end
  end
end
