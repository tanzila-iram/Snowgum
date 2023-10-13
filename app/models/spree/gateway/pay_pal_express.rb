# Empty class to handle STI and avoid errors for legacy reasons
# We have data that expects this to exist as a payment method, but it used to exist in a gem we no
# longer use.
module Spree
  class Gateway::PayPalExpress < Gateway

  end
end
