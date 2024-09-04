module Spree
  Taxon.class_eval do
    def taxonomy_position
      self.taxonomy.position
    end
  end
end
