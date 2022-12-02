FactoryBot.define do
  factory :spree_line_item, class: 'Spree::LineItem' do
    association(:order, factory: :spree_order)
    product do
      if order&.store&.present?
        create(:product, stores: [order.store])
      else
        create(:product)
      end
    end
    variant { product.master }
  end
end
