##
# Override the {Spree::Product} class, Only to force to load the extended scopes
module Spree
  Product.class_eval do
    include ProductScopesExtended
  end
end

