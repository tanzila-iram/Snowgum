module Spree
  module Checkout
    class Complete
      prepend Spree::ServiceModule::Base

      def call(order:, params: {})
        handle_eway_gateway_payment(order, params) unless params.empty?

        Spree::Dependencies.checkout_next_service.constantize.call(order: order) until cannot_make_transition?(order)

        if order.reload.complete?
          success(order)
        else
          failure(order)
        end
      end

      private

      def handle_eway_gateway_payment(order, params)
        payment = order.payments.checkout.from_credit_card.last

        return true unless payment&.payment_method&.type == 'Spree::Gateway::EwayRapid'

        payment.process!(params['card_params']) # pass card params from frontend

        success(order)
      end

      def cannot_make_transition?(order)
        order.complete? || order.errors.present?
      end
    end
  end
end
