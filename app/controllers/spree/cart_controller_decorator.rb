##
# Extend {Spree::Api::V2::Storefront::CartController} to handle deleting affiliate cookies and override
# #associate method.
module Spree
  module CartControllerDecorator
    extend ActiveSupport::Concern

    included do
      include ActionController::Callbacks

      before_action only: :empty do
        cookies.delete :affiliate_code
      end
    end

    ##
    # Extend Spree::Api::V2::Storefront::CartController#associate to refresh order.
    # This action is called when user logs in and associates the current cart to that user. In this process we want to
    # refresh the order to update club prices and totals.
    def associate
      result = super
      data = JSON.parse(result)['data']

      if data
        id = JSON.parse(result)['data']['id']
        order = Spree::Order.find(id)

        order.refresh! if order.user
      end
    end
  end
end

Spree::Api::V2::Storefront::CartController.prepend Spree::CartControllerDecorator
