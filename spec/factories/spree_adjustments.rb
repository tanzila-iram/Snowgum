FactoryBot.define do
  factory :spree_adjustment, class: 'Spree::Adjustment' do
    association(:adjustable, factory: :spree_order)
    association(:order, factory: :spree_order)
    amount { 100.0 }
    label { 'Shipping' }
    association(:source, factory: :tax_rate)
    eligible { true }

    factory :shipping_promotion_adjustment do
      association(:adjustable, factory: :spree_shipment)
      source_type { 'Spree::PromotionAction' }
    end
  end
end
