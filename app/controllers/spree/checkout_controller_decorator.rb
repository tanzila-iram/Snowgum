# Extend {Spree::Api::V2::Storefront::CheckoutController} to clear affiliate cookie on order complete
module Spree
  module CheckoutControllerDecorator
    include ActionController::Cookies

    def self.prepended(base)
      base.after_action :clear_affiliate_cookie, only: :update
    end

    ##
    # Clear affiliate cookie (if any) when order is complete and order affiliate code matches
    # cookie code
    def clear_affiliate_cookie
      if @order&.completed?
        cookie_code = cookies[:affiliate_code]
        cookies.delete :affiliate_code if @order.affiliate_code == cookie_code
      end
    end
  end
end

Spree::Api::V2::Storefront::CheckoutController.prepend Spree::CheckoutControllerDecorator
