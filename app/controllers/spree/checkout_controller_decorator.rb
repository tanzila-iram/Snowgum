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

    ##
    # Verifies a reCAPTCHA token and responds with a success or error message.
    def recaptcha_verify
      token = params[:recaptcha_token]
      verified = verify_recaptcha(response: token)

      if verified
        spree_current_order.update!(recaptcha_verified: true)

        render_serialized_payload(200) { { success: true } }
      else
        error = Recaptcha::Helpers.to_error_message(:verification_failed)
        render_error_payload(error)
      end
    end

    # Generates a client token for the Braintree Vzero Drop-In UI payment method.
    #
    # If the payment method is found and the order has been verified with reCAPTCHA,
    # the client token is rendered as a serialized payload. Otherwise, an error
    # payload is rendered.
    #
    # @return [void]
    def client_token
      order = spree_current_order
      payment_method = Spree::PaymentMethod.find_by(type: 'Spree::Gateway::BraintreeVzeroDropInUi', active: true)
      user = spree_current_user

      if order.total.to_f < 24
        render_error_payload("Gateway returned unexpected response, please ring #{CLIENT_DETAILS[:phone]}")
      elsif payment_method && order.recaptcha_verified?
        token = payment_method.client_token(order, user)
        render_serialized_payload { { client_token: token } }
      else
        render_error_payload('Unable to generate client token')
      end
    end
  end
end

Spree::Api::V2::Storefront::CheckoutController.prepend Spree::CheckoutControllerDecorator
