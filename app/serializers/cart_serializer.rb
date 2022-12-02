# API serializer to extend cart attributes
class CartSerializer < Spree::V2::Storefront::CartSerializer
  attribute :club_price_savings do |cart|
    savings = 0

    cart.line_items.each do |li|
      price = li.price
      member_price = li.product.member_price
      savings += price - member_price if member_price
    end

    savings
  end
end
