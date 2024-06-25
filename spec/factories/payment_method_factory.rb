FactoryBot.define do
  factory :gift_card_payment_method, parent: :payment_method, class: Spree::PaymentMethod::GiftCard do
    type { "Spree::PaymentMethod::GiftCard" }
    name { "Gift Card" }
    description { "Gift Card" }
    active { true }
    auto_capture { true }
  end
end
