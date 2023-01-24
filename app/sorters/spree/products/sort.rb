# Overriding {Spree::Products::Sort} to include sorting by Product.member_price and Product.name
module Spree
  module Products
    class Sort < ::Spree::BaseSorter
      def initialize(scope, current_currency, params = {}, allowed_sort_attributes = [])
        super(scope, params, allowed_sort_attributes)
        @currency = params[:currency] || current_currency
      end

      def call
        products = by_param_attributes(scope)
        products = by_price(products)
        products = by_sku(products)
        products = by_member_price(products)
        products = by_name(products)

        products.distinct
      end

      private

      attr_reader :sort, :scope, :currency, :allowed_sort_attributes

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

      def by_member_price(scope)
        return scope unless (value = sort_by?('member_price'))

        order = "COALESCE(#{Spree::Product.table_name}.member_price, #{Spree::Price.table_name}.amount)"

        scope.joins(master: :prices).
          select("#{Spree::Product.table_name}.*, #{order}").
          distinct.
          where(spree_prices: { currency: currency }).
          order(Arel.sql("#{order} #{value[1]}"))
      end

      def by_name(scope)
        return scope unless (value = sort_by?('name'))

        scope.select("#{Spree::Product.table_name}.*, #{Spree::Product.table_name}.name").
          order("#{Spree::Product.table_name}.name #{value[1]}")
      end

      def sort_by?(field)
        sort.detect { |s| s[0] == field }
      end
    end
  end
end
