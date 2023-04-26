# Configure Spree Preferences
#
# Note: Initializing preferences available within the Admin will overwrite any changes that were made through the user interface when you restart.
#       If you would like users to be able to update a setting with the Admin it should NOT be set here.
#
# Note: If a preference is set here it will be stored within the cache & database upon initialization.
#       Just removing an entry from this initializer will not make the preference value go away.
#       Instead you must either set a new value or remove entry, clear cache, and remove database entry.
#
# In order to initialize a setting do:
# config.setting_name = 'new value'
Spree.config do |config|
  # Example:
  # Uncomment to stop tracking inventory levels in the application
  # config.track_inventory_levels = false
end

require 'spree/core/product_filters'

Spree::Backend::Config[:admin_orders_per_page] = 75

Spree.user_class = 'Spree::User'

# Permitted attributes
Spree::PermittedAttributes.address_attributes << :authority_to_leave
Spree::PermittedAttributes.address_attributes << :business_name

Spree::PermittedAttributes.line_item_attributes << :gift_card

Spree::PermittedAttributes.product_attributes << :wholesale_price
Spree::PermittedAttributes.product_attributes << :wholesale_only
Spree::PermittedAttributes.product_attributes << :member_only
Spree::PermittedAttributes.product_attributes << :member_price

Spree::PermittedAttributes.taxon_attributes << :featured

Spree::PermittedAttributes.user_attributes << :first_name
Spree::PermittedAttributes.user_attributes << :last_name
Spree::PermittedAttributes.user_attributes << :stamina_customer_number


# API Dependencies
Spree::Api::Dependencies.storefront_cart_serializer = 'CartSerializer'
Spree::Api::Dependencies.storefront_product_serializer = 'ProductSerializer'
Spree::Api::Dependencies.storefront_store_serializer = 'StoreSerializer'
Spree::Api::Dependencies.storefront_taxon_serializer = 'TaxonSerializer'
Spree::Api::Dependencies.storefront_user_serializer = 'UserSerializer'
Spree::Api::Dependencies.storefront_find_by_variant_finder = 'VariantSerializer'
Spree::Api::Dependencies.storefront_address_serializer = 'AddressSerializer'


# Promotion Rules
Rails.application.config.after_initialize do
  Rails.application.config.spree.promotions.rules.concat [
    Spree::Promotion::Rules::Affiliate,
    Spree::Promotion::Rules::FreeStandardShipping
  ]
end
