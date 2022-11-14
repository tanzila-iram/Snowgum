# API serializer to extend slide attributes
class SlideSerializer < Spree::V2::Storefront::BaseSerializer
  attributes :link_url, :name, :position, :published

  attribute :image do |slide|
    slide.image&.url
  end
end
