class TaxonSerializer < Spree::V2::Storefront::TaxonSerializer
  attribute :featured

  attribute :header_banner do |taxon|
    taxon.icon&.original_url
  end
end
