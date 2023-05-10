module Spree
  module Api
    module V2
      module Storefront
        module CheckoutControllerDecorator
          def complete
            spree_authorize! :update, spree_current_order, order_token

            result = complete_service.call(order: spree_current_order, params: params)

            render_order(result)
          end

          private

          def payment_params; end
        end
      end
    end
  end
end
::Spree::Api::V2::Storefront::CheckoutController.prepend ::Spree::Api::V2::Storefront::CheckoutControllerDecorator