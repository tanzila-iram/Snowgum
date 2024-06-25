FactoryBot.define do
  factory :spree_payment, class: 'Spree::Payment' do
    association(:order, factory: :spree_order)
    amount        { 45.75 }
    state         { 'checkout' }
    response_code { '12345' }

    payment_method { create(:credit_card_payment_method, stores: [order.store]) }
    association(:source, factory: :credit_card)
  end

  factory :spree_check_payment, class: Spree::Payment do
    payment_method { create(:check_payment_method, stores: [order.store]) }
  end

  factory :spree_gift_card_payment, class: Spree::Payment do
    payment_method { create(:gift_card_payment_method, stores: [order.store]) }
    association(:source, factory: :spree_gift_card)
  end
end
