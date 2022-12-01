require 'spec_helper'

RSpec.describe Spree::Promotion::Rules::Product, type: :model do
  describe '#eligible_products' do
    it 'returns products by association' do
      create(:base_product)
      product = create(:base_product)
      product_promotion_rule = create(:spree_product_promotion_rule, product: product)
      rule = create(:spree_promotion_rules_product, product_promotion_rules: [product_promotion_rule])

      expect(rule.eligible_products).to eq([product])
    end
  end

  describe '#applicable?' do
    before do
      @rule = build_stubbed(:spree_promotion_rules_product)
    end

    it 'returns "true" if promotable is a Spree::Order object' do
      order = build_stubbed(:order)

      expect(@rule.applicable?(order)).to be true
    end

    it 'returns "false" if promotable is not a Spree::Order object' do
      expect(@rule.applicable?(nil)).to be false
    end
  end

  describe '#eligible?' do
    it 'returns true if no eligible products' do
      rule = create(:spree_promotion_rules_product, product_promotion_rules: [])
      order = create(:spree_order)

      expect(rule.eligible?(order)).to be true
    end

    context 'with eligible products' do
      NUMBERED_POLICIES = [
        { policy: 'all', count: 101 },
        { policy: 'any', count: 1 },
        { policy: 'two', count: 2 },
        { policy: 'three', count: 3 },
        { policy: 'four', count: 4 },
        { policy: 'five', count: 5 },
        { policy: 'six', count: 6 },
        { policy: 'eight', count: 8 },
        { policy: 'ten', count: 10 },
        { policy: 'twenty', count: 20 },
        { policy: 'fifty', count: 50 },
        { policy: 'hundred', count: 100 },
        { policy: 'none', count: 1 }
      ].each do |np|
        context "when preferred match policy is '#{np[:policy]}'" do
          before do
            np[:count].times do
              @product = create(:base_product)
              create(:spree_product_promotion_rule, product: @product)
            end

            @rule = create(:spree_promotion_rules_product,
                           product_promotion_rules: Spree::ProductPromotionRule.all)
            @order = create(:spree_order)

            if np[:policy] == 'any'
              @random_product = create(:base_product)
              create(:spree_product_promotion_rule, product: @random_product)
            end

            allow_any_instance_of(Spree::Promotion::Rules::Product).to receive(:preferred_match_policy) { np[:policy] }
          end

          it "returns 'true' if at least #{np[:policy]} order products match eligible products" do
            if np[:policy] == 'none'
              order_product = create(:base_product)
              create(:line_item, order: @order, product: order_product)
            else
              Spree::Product.limit(np[:count]).each do |p|
                create(:line_item, order: @order, product: p)
                create(:line_item, order: @order, product: @random_product) if np[:policy] == 'any'
                # Need to add eligible products or it will fail on any because it chooses the random one instead
                create(:line_item, order: @order, product: @product) if np[:policy] == 'any'
              end
            end

            expect(@rule.eligible?(@order.reload)).to be true
          end

          it 'returns "false" if not enough order products match eligible products' do
            products = Spree::Product.limit(np[:count] - 1)
            products = [@random_product] if np[:policy] == 'any'
            products = Spree::Product.limit(np[:count]) if np[:policy] == 'none'

            products.each do |p|
              create(:line_item, order: @order, product: p)
            end

            expect(@rule.eligible?(@order)).to be false
          end
        end
      end
    end
  end

  describe '#actionable?' do
    it 'returns true when promotion rule products include line item product' do
      product = create(:base_product)
      promotion_rule = create(:spree_product_promotion_rule, product: product)
      rule = create(:spree_promotion_rules_product, product_promotion_rules: [promotion_rule])
      order = create(:spree_order)
      line_item = create(:line_item, order: order, product: product)

      %w[any two three four five six eight ten twenty fifty hundred all].each do |p|
        allow_any_instance_of(Spree::Promotion::Rules::Product).to receive(:preferred_match_policy) { p }
        expect(rule.actionable?(line_item)).to be true
      end
    end

    it 'returns true when promotion rule products exclude line item product when match policy is "none"' do
      product = create(:base_product)
      promotion_rule = create(:spree_product_promotion_rule, product: product)
      rule = create(:spree_promotion_rules_product, product_promotion_rules: [promotion_rule])
      order = create(:spree_order)
      order_product = create(:base_product)
      line_item = create(:line_item, order: order, product: order_product)

      allow_any_instance_of(Spree::Promotion::Rules::Product).to receive(:preferred_match_policy) { 'none' }
      expect(rule.actionable?(line_item)).to be true
    end

    it 'handles unexpected match policy' do
      rule = create(:spree_promotion_rules_product)
      order = create(:spree_order)
      order_product = create(:base_product)
      line_item = create(:line_item, order: order, product: order_product)

      allow_any_instance_of(Spree::Promotion::Rules::Product).to receive(:preferred_match_policy) { 'error' }
      expect{ rule.actionable?(line_item) }.to raise_error 'unexpected match policy: "error"'
    end
  end

  describe '#product_ids_string=' do
    it 'applies array of product IDs to rule products association' do
      create(:base_product, id: 123)
      create(:base_product, id: 456)
      rule = build(:spree_promotion_rules_product, product_ids_string: ['', 123, 456, nil])

      expect(rule.product_ids).to eq([123, 456])
    end
  end
end
