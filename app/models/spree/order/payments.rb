##
# Override to handle GiftCard being added to total
module Spree
  class Order < Spree::Base
    module Payments
      extend ActiveSupport::Concern # FIXME: this module is not required to be a concern
      included do
        # processes any pending payments and must return a boolean as it's
        # return value is used by the checkout state_machine to determine
        # success or failure of the 'complete' event for the order
        #
        # Returns:
        #
        # - true if all pending_payments processed successfully
        #
        # - true if a payment failed, ie. raised a GatewayError
        #   which gets rescued and converted to TRUE when
        #   :allow_checkout_on_gateway_error is set to true
        #
        # - false if a payment failed, ie. raised a GatewayError
        #   which gets rescued and converted to FALSE when
        #   :allow_checkout_on_gateway_error is set to false
        #
        def process_payments!
          process_payments_with(:process!)
        end

        def authorize_payments!
          process_payments_with(:authorize!)
        end

        def capture_payments!
          process_payments_with(:purchase!)
        end

        def pending_payments
          payments.pending
        end

        def unprocessed_payments
          payments.select(&:checkout?)
        end

        private

          ##
          # Processes payments using the specified method.
          #
          # This method iterates through unprocessed payments and attempts to process them using the provided method
          # until the total payment amount is reached or all unprocessed payments have been attempted.
          #
          # @param method [Symbol] The payment processing method to be called on each payment.
          #
          # @return [Boolean, nil] Returns nil if there's nothing to pay or if payments are successfully processed.
          # Returns the result of Spree::Config[:allow_checkout_on_gateway_error] if a gateway error occurs.
          #
          # @raise [Core::GatewayError] If there are no unprocessed payments available.
          def process_payments_with(method)
            # Don't run if there is nothing to pay.
            return if payment_total >= total

            # Prevent orders from transitioning to complete without a successfully processed payment.
            raise Core::GatewayError, Spree.t(:no_payment_found) if unprocessed_payments.empty?

            unprocessed_payments.each do |payment|
              break if payment_total >= total

              payment.public_send(method)

              next unless payment.completed?

              # Ensure store credits and other partial payments are not double-counted.
              if payment.source.is_a?(Spree::StoreCredit)
                next if payment.amount > total_without_pending_store_credits
              elsif !payment.source.is_a?(Spree::GiftCard) && (payment_total != total_without_pending_store_credits)
                self.payment_total += payment.amount
              end
            end
          rescue Core::GatewayError => e
            result = !!Spree::Config[:allow_checkout_on_gateway_error]
            errors.add(:base, e.message) && (return result)
          end

          ##
          # Pending store credits are not added to `self.payment_total`.
          # It can cause a situation where the amount of the credit card payment reduced with store credits
          # may be added twice to `self.payment_total` causing wrong `order.outstanding_balance`
          # calculations and thus an incorrect payment state.
          #
          # @return [Float] The total amount minus pending store credit payments.
          def total_without_pending_store_credits
            total - payments.map { |p| p.amount if p.source.is_a?(Spree::StoreCredit) && p.pending? }.sum(&:to_f)
          end
      end
    end
  end
end
