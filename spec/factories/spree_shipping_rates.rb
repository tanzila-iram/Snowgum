FactoryBot.define do
  factory :spree_shipping_rates, class: 'Spree::ShippingRate' do
    shipping_method
  end
end
