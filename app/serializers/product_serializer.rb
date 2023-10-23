class ProductSerializer < Spree::V2::Storefront::ProductSerializer
  attribute :member_only
  attribute :member_price
  attribute :wholesale_only
  attribute :wholesale_price
  attribute :discontinue_on

  attribute :active_variants do |product|
    product.variants.not_discontinued.map { |a| Spree::V2::Storefront::VariantSerializer&.new(a) }
  end

  has_many :advertised_promotions, serializer: Spree::V2::Storefront::PromotionSerializer do |product|
    product.promotions.advertised.active
  end
end
