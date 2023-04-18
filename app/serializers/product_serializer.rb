class ProductSerializer < Spree::V2::Storefront::ProductSerializer
  attribute :member_only
  attribute :member_price
  attribute :wholesale_only
  attribute :wholesale_price
  attribute :discontinue_on
end
