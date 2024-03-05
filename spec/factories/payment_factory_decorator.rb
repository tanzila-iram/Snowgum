# Copied from spree_braintree_vzero-e1564d7ccb6a/spec/factories/braintree_payment_factory.rb
FactoryBot.define do
  factory :braintree_vzero_payment, class: Spree::Payment do
    association(:order, factory: :spree_order)
    association(:source, factory: :braintree_checkout)

    amount { 12.73 }
    state { 'checkout' }
    braintree_nonce { 'fake-valid-nonce' }
    payment_method { create(:vzero_dropin_ui_gateway, stores: [order.store]) }
  end

  factory :braintree_vzero_paypal_payment, class: Spree::Payment do
    amount { 0 }
    association(:payment_method, factory: :vzero_paypal_gateway)
    association(:source, factory: :braintree_checkout)
    order
    state { 'checkout' }
    braintree_nonce { 'fake-valid-nonce' }
  end

  factory :braintree_vzero_failed_paypal_payment, class: Spree::Payment do
    amount { 0 }
    association(:payment_method, factory: :vzero_paypal_gateway)
    association(:source, factory: :braintree_checkout)
    order
    state { 'checkout' }
    braintree_nonce { 'fake-invalid-nonce' }
  end
end
