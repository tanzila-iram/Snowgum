# Extend Spree::Taxonomy class to include after save behaviour
module Spree
  Taxonomy.class_eval do
    # Touch root Taxonomy to ensure that the cache is invalidated for the taxonomy tree, allowing the changes to be
    # reflected on the front-end.
    after_save do
      root.touch
    end
  end
end
