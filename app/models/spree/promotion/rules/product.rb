# Overriding /spree_core-3.1.0/app/models/spree/promotion/rules/product.rb
# A rule to limit a promotion based on products in the order.
# Can require all or any of the products to be present.
# Valid products either come from assigned product group or are assingned directly to the rule.
module Spree
  class Promotion
    module Rules
      class Product < PromotionRule
        has_many :product_promotion_rules, class_name: 'Spree::ProductPromotionRule',
          foreign_key: :promotion_rule_id
        has_many :products, through: :product_promotion_rules, class_name: 'Spree::Product'

        MATCH_POLICIES = %w(any two three four five six eight ten twenty fifty hundred all none)
        preference :match_policy, :string, default: MATCH_POLICIES.first

        # scope/association that is used to test eligibility
        def eligible_products
          products
        end

        def applicable?(promotable)
          promotable.is_a?(Spree::Order)
        end

        def eligible?(order, options = {})
          return true if eligible_products.empty?

          applicable_products = (order.products & eligible_products).any?
          applicable_qty = order.line_items.select{ |li|
            eligible_products.include?(li.product)
          }.sum(&:quantity)

          if preferred_match_policy == 'all'
            unless eligible_products.all? { |p| order.products.include?(p) }
              eligibility_errors.add(:base, eligibility_error_message(:missing_product))
            end
          elsif preferred_match_policy == 'any'
            unless order.products.any? { |p| eligible_products.include?(p) }
              eligibility_errors.add(:base, eligibility_error_message(:no_applicable_products))
            end
          elsif preferred_match_policy == 'two'
            unless applicable_products && applicable_qty >=2
              eligibility_errors.add(:base, eligibility_error_message(:need_two_applicable_products))
            end
          elsif preferred_match_policy == 'three'
            unless applicable_products && applicable_qty >=3
              eligibility_errors.add(:base, eligibility_error_message(:need_three_applicable_products))
            end
          elsif preferred_match_policy == 'four'
            unless applicable_products && applicable_qty >= 4
              eligibility_errors.add(:base, eligibility_error_message(:need_four_applicable_products))
            end
          elsif preferred_match_policy == 'five'
            unless applicable_products && applicable_qty >= 5
              eligibility_errors.add(:base, eligibility_error_message(:need_five_applicable_products))
            end
          elsif preferred_match_policy == 'six'
            unless applicable_products && applicable_qty >= 6
              eligibility_errors.add(:base, eligibility_error_message(:need_six_applicable_products))
            end
          elsif preferred_match_policy == 'eight'
            unless applicable_products && applicable_qty >= 8
              eligibility_errors.add(:base, eligibility_error_message(:need_eight_applicable_products))
            end
          elsif preferred_match_policy == 'ten'
            unless applicable_products && applicable_qty >= 10
              eligibility_errors.add(:base, eligibility_error_message(:need_ten_applicable_products))
            end
          elsif preferred_match_policy == 'twenty'
            unless applicable_products && applicable_qty >= 20
              eligibility_errors.add(:base, eligibility_error_message(:need_twenty_applicable_products))
            end
          elsif preferred_match_policy == 'fifty'
            unless applicable_products && applicable_qty >= 50
              eligibility_errors.add(:base, eligibility_error_message(:need_fifty_applicable_products))
            end
          elsif preferred_match_policy == 'hundred'
            unless applicable_products && applicable_qty >= 100
              eligibility_errors.add(:base, eligibility_error_message(:need_hundred_applicable_products))
            end
          else
            unless order.products.none? { |p| eligible_products.include?(p) }
              eligibility_errors.add(:base, eligibility_error_message(:has_excluded_product))
            end
          end

          eligibility_errors.empty?
        end

        def actionable?(line_item)
          case preferred_match_policy
          when 'any', 'two', 'three', 'four', 'five', 'six', 'eight', 'ten', 'twenty', 'fifty', 'hundred', 'all'
            product_ids.include? line_item.variant.product_id
          when 'none'
            product_ids.exclude? line_item.variant.product_id
          else
            raise "unexpected match policy: #{preferred_match_policy.inspect}"
          end
        end

        def product_ids_string
          product_ids.join(',')
        end

        def product_ids_string=(s)
          self.product_ids = s.to_s.split(',').map(&:strip)
        end
      end
    end
  end
end
