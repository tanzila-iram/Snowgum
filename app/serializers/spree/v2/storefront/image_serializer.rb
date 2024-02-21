module Spree
  module V2
    module Storefront
      class ImageSerializer < BaseSerializer
        include ::Spree::Api::V2::ImageTransformationConcern

        set_type :image

        attributes :styles, :position, :alt, :original_url

        attribute :s3_original_url do |image|
          image.attachment.url
        end
      end
    end
  end
end
