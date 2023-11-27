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

  attribute :gift_card do |cart|
    cart.total_applied_gift_card
  end

  attribute :balance do |cart|
    cart.order_total_after_store_credit
  end

  has_many :order_promotions, object_method_name: :valid_promotions,
    id_method_name: :valid_promotion_ids, serializer: Spree::V2::Storefront::OrderPromotionSerializer
end
