FactoryBot.define do
  factory :spree_product_promotion_rule, class: 'Spree::ProductPromotionRule' do
    product
    promotion_rule
  end
end
