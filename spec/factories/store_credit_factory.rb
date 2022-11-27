FactoryBot.define do
  factory :spree_store_credit, class: 'Spree::StoreCredit' do
    user { create(:spree_user) }
    created_by { create(:spree_user) }
    category { create(:store_credit_category) }
    amount { 150.00 }
    currency { 'USD' }
    credit_type { create(:primary_credit_type) }
  end
end
