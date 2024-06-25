FactoryBot.define do
  factory :spree_gift_card, class: 'Spree::GiftCard' do |_f|
    email { 'test@test.com' }
    name { 'Test Name' }
    current_value { 10.00 }
    original_value { 10.00 }
    variant
    enabled { true }
  end
end
