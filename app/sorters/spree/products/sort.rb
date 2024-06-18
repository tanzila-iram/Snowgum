# Overriding {Spree::Products::Sort} to include default sorting and sorting by Product.member_price
# and Product.name
module Spree
  module Products
    class Sort < ::Spree::BaseSorter
      def initialize(scope, current_currency, params = {}, allowed_sort_attributes = [])
        super(scope, params, allowed_sort_attributes)
        @currency = params[:currency] || current_currency
        @name = params[:filter][:name] if params[:filter].present?
      end

      def call
        products = by_param_attributes(scope)
        products = by_default(products)
        products = by_price(products)
        products = by_sku(products)
        products = by_member_price(products)
        products = by_name(products)

        products.distinct
      end

      private

      attr_reader :sort, :scope, :currency, :allowed_sort_attributes, :name

      def by_price(scope)
        return scope unless (value = sort_by?('price'))

        scope.joins(master: :prices).
          select("#{Spree::Product.table_name}.*, #{Spree::Price.table_name}.amount").
          distinct.
          where(spree_prices: { currency: currency }).
          order("#{Spree::Price.table_name}.amount #{value[1]}")
      end

      def by_sku(scope)
        return scope unless (value = sort_by?('sku'))

        select_product_attributes = if scope.to_sql.include?("#{Spree::Product.table_name}.*")
                                      ''
                                    else
                                      "#{Spree::Product.table_name}.*, "
                                    end

        scope.joins(:master).
          select("#{select_product_attributes}#{Spree::Variant.table_name}.sku").
          where(Spree::Variant.table_name.to_s => { is_master: true }).
          order("#{Spree::Variant.table_name}.sku #{value[1]}")
      end

      ##
      # Sort by member_price if present, otherwise fallback to sorting by amount
      # @param scope (Spree::Product::ActiveRecord_Relation)
      # @return (Spree::Product::ActiveRecord_Relation)
      def by_member_price(scope)
        return scope unless (value = sort_by?('member_price'))

        order = "COALESCE(#{Spree::Product.table_name}.member_price, #{Spree::Price.table_name}.amount)"

        scope.joins(master: :prices).
          select("#{Spree::Product.table_name}.*, #{order}").
          distinct.
          where(spree_prices: { currency: currency }).
          order(Arel.sql("#{order} #{value[1]}"))
      end

      ##
      # Sort by name
      # @param scope (Spree::Product::ActiveRecord_Relation)
      # @return (Spree::Product::ActiveRecord_Relation)
      def by_name(scope)
        return scope unless (value = sort_by?('name'))

        quoted_name = ActiveRecord::Base.connection.quote_string(name)
        table = Spree::Product.table_name
        title_snowgum = "CASE WHEN #{table}.name ILIKE '%snowgum%' AND #{table}.name ILIKE '%#{quoted_name}%' THEN 1 ELSE 2 END"
        title = "CASE WHEN #{table}.name ILIKE '%#{quoted_name}%' THEN 1 ELSE 2 END"
        keywords_snowgum = "CASE WHEN #{table}.name ILIKE '%snowgum%' AND #{table}.meta_keywords ILIKE '%#{quoted_name}%' THEN 1 ELSE 2 END"
        keywords = "CASE WHEN #{table}.meta_keywords ILIKE '%#{quoted_name}%' THEN 1 ELSE 2 END"
        description_snowgum = "CASE WHEN #{table}.name ILIKE '%snowgum%' AND #{table}.description ILIKE '%#{quoted_name}%' THEN 1 ELSE 2 END"
        description = "CASE WHEN #{table}.description ILIKE '%#{quoted_name}%' THEN 1 ELSE 2 END"
        other = "UPPER(#{table}.name)"
        order = "#{title_snowgum}, #{title}, #{keywords_snowgum}, #{keywords}, #{description_snowgum}, #{description}, #{other}"

        scope.select("#{Spree::Product.table_name}.*, #{order}").reorder(Arel.sql("#{order} #{value[1]}"))
      end

      ##
      # Sort by default product position determined by linked spree_products_taxons table.
      # Use this sort in absence of specified sort order.
      # @param scope (Spree::Product::ActiveRecord_Relation)
      # @return (Spree::Product::ActiveRecord_Relation)
      def by_default(scope)
        return scope if sort.any?

        scope.select("#{Spree::Product.table_name}.*, #{Spree::Classification.table_name}.position").
          joins(:classifications).order('spree_products_taxons.position ASC')
      end

      def sort_by?(field)
        sort.detect { |s| s[0] == field }
      end
    end
  end
end
