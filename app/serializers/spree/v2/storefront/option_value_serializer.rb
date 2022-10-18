# This may not be the best way but the only way I could override:
# spree_api-4.4.0/app/serializers/spree/v2/storefront/option_value_serializer.rb

module Spree
  module V2
    module Storefront
      class OptionValueSerializer < BaseSerializer
        ActiveStorage::Current.host = ENV['APP_SELF_URL']

        set_type :option_value

        attributes :name, :presentation, :position, :public_metadata
        attribute :image_preview do |option_value|
          option_value.image.url
        end

        belongs_to :option_type
      end
    end
  end
end
