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
        render_serialized_payload(200) { { success: true } }
      else
        error = Recaptcha::Helpers.to_error_message(:verification_failed)
        render_error_payload(error)
      end
    end

    def client_token
      payment_method = Spree::PaymentMethod.find_by(type: 'Spree::Gateway::BraintreeVzeroDropInUi', active: true)

      if payment_method
        token = payment_method.client_token(spree_current_order, spree_current_user)
        render_serialized_payload { { client_token: token } }
      else
        render_error_payload('Unable to generate client token')
      end
    end
  end
end

Spree::Api::V2::Storefront::CheckoutController.prepend Spree::CheckoutControllerDecorator
