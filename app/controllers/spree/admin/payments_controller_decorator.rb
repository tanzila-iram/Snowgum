##
# Override PaymentsController#index to get current transaction status from Braintree
module Spree
  Admin::PaymentsController.class_eval do
    def index
      @payments = @order.payments.includes(refunds: :reason)

      refresh_braintree_payments

      @refunds = @payments.flat_map(&:refunds)

      redirect_to new_admin_order_payment_url(@order) if @payments.empty?
    end

    private

    def refresh_braintree_payments
      return unless @payments.braintree.any?

      braintree = Gateway::BraintreeVzeroBase.first.provider

      @payments.braintree.each do |payment|
        checkout = payment.source
        checkout.state = braintree::Transaction.find(checkout.transaction_id).status rescue nil
        checkout.save if checkout.state_changed?
      end
    end
  end
end
