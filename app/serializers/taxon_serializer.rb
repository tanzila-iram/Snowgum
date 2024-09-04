class TaxonSerializer < Spree::V2::Storefront::TaxonSerializer
  attribute :featured
  attribute :hide_from_nav
  attribute :taxonomy_position
end
