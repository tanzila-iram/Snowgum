module Spree
  module Checkout
    class Complete
      prepend Spree::ServiceModule::Base

      def call(order:, params: {})
        handle_eway_gateway_payment(order, params)

        Spree::Dependencies.checkout_next_service.constantize.call(order: order) until cannot_make_transition?(order)

        if order.reload.complete?
          success(order)
        else
          failure(order)
        end
      end

      private

      def handle_eway_gateway_payment(order, params)
        # retrieve payment_method and check if eWay
        # handle payment.process for eWay
        # move forward if not eWay
        success(order)
      end

      def cannot_make_transition?(order)
        order.complete? || order.errors.present?
      end
    end
  end
end
