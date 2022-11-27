FactoryBot.define do
  factory :spree_payment, class: 'Spree::Payment' do
    association(:order, factory: :spree_order)
    amount        { 45.75 }
    state         { 'checkout' }
    response_code { '12345' }

    payment_method { create(:credit_card_payment_method, stores: [order.store]) }
    association(:source, factory: :credit_card)
  end
end
