class ProductSerializer < Spree::V2::Storefront::ProductSerializer
  attribute :discontinue_on
  attribute :member_only
  attribute :member_price
  attribute :meta_title
  attribute :wholesale_only
  attribute :wholesale_price

  attribute :active_variants do |product|
    product.variants.not_discontinued.map do |variant|
      Spree::V2::Storefront::VariantSerializer.new(variant).serializable_hash[:data][:attributes].merge(
        images: variant.images.map { |image| { id: image.id, url: image.url(:large) } }
      )
    end
  end

  has_many :advertised_promotions, serializer: Spree::V2::Storefront::PromotionSerializer do |product|
    product.promotions.advertised.active
  end
end
