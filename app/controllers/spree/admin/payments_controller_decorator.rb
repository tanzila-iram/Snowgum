##
# Override PaymentsController
module Spree
  module Admin
    module PaymentsControllerDecorator
      ##
      # Overriding spree_braintree_vzero/app/controllers/spree/admin/payments_controller_decorator.rb
      # This override itself was an override of Spree::Admin::PaymentsController
      # It added braintree handling, however it failed to properly #reload @order and @payment
      # when deciding whether to call @order.process!
      def create
        invoke_callbacks(:create, :before)
        @payment ||= @order.payments.build(object_params)
        # not only credit card may require source
        if @payment.payment_method.source_required?
          if params[:card].present? && params[:card] != 'new'
            @payment.source = @payment.payment_method.payment_source_class.find_by_id(params[:card])
          end
        elsif @payment.payment_source.is_a?(Spree::Gateway::BraintreeVzeroBase)
          @payment.braintree_token = params[:payment_method_token]
          @payment.braintree_nonce = params[:payment_method_nonce]
          @payment.source = Spree::BraintreeCheckout.create!(admin_payment: true)
        end

        begin
          if @payment.save
            invoke_callbacks(:create, :after)
            # Transition order as far as it will go.
            while @order.next; end
            # If "@order.next" didn't trigger payment processing already (e.g. if the order was
            # already complete) then trigger it manually now
            @payment.process! if @order.reload.completed? && @payment.reload.checkout?
            flash[:success] = flash_message_for(@payment, :successfully_created)
            redirect_to admin_order_payments_path(@order)
          else
            invoke_callbacks(:create, :fails)
            flash[:error] = Spree.t(:payment_could_not_be_created)
            render :new
          end
        rescue Spree::Core::GatewayError => e
          invoke_callbacks(:create, :fails)
          flash[:error] = e.message.to_s
          redirect_to new_admin_order_payment_path(@order)
        end
      end

      ##
      # Refresh braintree payments and credit card payments when we load payments list.
      # This enables us to get an accurate status from Braintree.
      def index
        @payments = @order.payments.includes(refunds: :reason)

        refresh_braintree_payments
        refresh_credit_card_payments

        @refunds = @payments.flat_map(&:refunds)

        redirect_to new_admin_order_payment_url(@order) if @payments.empty?
      end

      ##
      # Overriding #new action to set Braintree client token before calling superclass' #new method
      def new
        gateway = Spree::Gateway::BraintreeVzeroDropInUi.active.first
        @client_token = gateway.client_token(@order, @order.user)

        super
      end

      private

      def refresh_braintree_payments
        return unless @payments.braintree.any?

        provider = Gateway::BraintreeVzeroBase.first.provider

        @payments.braintree.completed.each do |payment|
          checkout = payment.source
          transaction = provider::Transaction.find(checkout.transaction_id)

          if transaction
            checkout.state = transaction.status
            checkout.save if checkout.state_changed?

            payment.update!(payment_type: transaction.payment_instrument_type)
          end
        end
      end

      def refresh_credit_card_payments
        return unless @payments.credit_card.any?

        # Braintree provider needs to be called here to properly configure braintree gem.
        Gateway::BraintreeGateway.first.provider

        @payments.credit_card.each do |payment|
          braintree_status = ::Braintree::Transaction.find(payment.response_code).status rescue nil

          if braintree_status
            payment_state = case braintree_status
            when 'authorized', 'settlement_pending'
              'pending'
            when 'voided'
              'void'
            when 'settled', 'submitted_for_settlement', 'settling'
              'completed'
            else
              'failed'
            end

            payment.update!(state: payment_state)
          end
        end
      end
    end
  end
end

::Spree::Admin::PaymentsController.prepend(Spree::Admin::PaymentsControllerDecorator)
