# API serializer to extend store attributes
class StoreSerializer < Spree::V2::Storefront::StoreSerializer
  has_many :slides, -> { Spree::Slide.published }
end
