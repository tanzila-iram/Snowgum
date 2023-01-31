# Override {Spree::Api::V2::ResourceController} in order to hanbdle setting affiliate code cookie.
# This is a base level controller executed with most API requests so we can ensure cookie behaviour works when visting
# any page as long as front end submits correct query string params.
module Spree
  module ResourceControllerDecorator
    include ActionController::Cookies
    include Spree::Api::V2::Storefront::OrderConcern

    def self.prepended(base)
      base.after_action :handle_affiliate
    end

    private

    ##
    # Handle updating current order with passed in cookie and applying promotion if applicable.
    def handle_affiliate
      separator = ','
      affiliate_code = (params[:ac] || cookies[:affiliate_code] || '').split(separator)
      order = spree_current_order

      if affiliate_code.any?
        if order
          current_affiliate_code = (order.affiliate_code || '').split(separator)
          combined_affiliate_codes = (current_affiliate_code | affiliate_code).join(separator)

          order.update_column(:affiliate_code, combined_affiliate_codes)
        end

        affiliate_code.each do |ac|
          promotion = Spree::Promotion.active.find_by(code: ac)
          promotion.activate(order: order) if promotion && promotion.eligible?(order)
        end

        cookies[:affiliate_code] = { value: affiliate_code.join(separator), expires: 20.years.from_now }
      elsif order
        promos = order.promotions.joins(:promotion_rules).
          where(spree_promotion_rules: { type: 'Spree::Promotion::Rules::Affiliate' })
        codes = promos.pluck(:code)

        cookies[:affiliate_code] = { value: codes.join(separator), expires: 20.years.from_now } if codes.any?
      end
    end
  end
end

Spree::Api::V2::ResourceController.prepend Spree::ResourceControllerDecorator
