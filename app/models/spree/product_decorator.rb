##
# Override the {Spree::Product} class, Only to force to load the extended scopes
module Spree
  Product.class_eval do
    include ProductScopesExtended

    ##
    # Override Spree method so we can utilise AND conditions when we enter multiple words on a
    # search
    # @param fields (Array) Array if fields we are testing against values
    # @param values (Array)
    # @return (ActiveRecord::Relation)
    def self.like_any(fields, values)
      conditions = fields.map do |f|
        values.map { |v|
          arel_table[f].matches("%#{v}%")
        }.inject(:and)
      end

      where conditions.inject(:or)
    end
  end
end

