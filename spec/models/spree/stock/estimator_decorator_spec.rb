require 'spec_helper'

RSpec.describe Spree::Stock::Estimator, type: :model do
  describe '#choose_default_shipping_rate' do
    before do
      order = build(:spree_order)
      @estimator = Spree::Stock::Estimator.new(order)
    end

    it 'returns nil if shipping rates empty' do
      expect(@estimator.send(:choose_default_shipping_rate, [])).to be nil
    end

    it 'sets default rate to selected if found' do
      default_method = create(:shipping_method, code: 'FREE DEFAULT')
      default_rate = build(:spree_shipping_rates, shipping_method: default_method)
      shipping_rate = build(:spree_shipping_rates)

      @estimator.send(:choose_default_shipping_rate, [default_rate, shipping_rate])

      expect(default_rate.selected).to be true
      expect(shipping_rate.selected).to be false
    end

    it 'sets lowest cost rate to selected if no default found' do
      lowest_rate = build(:spree_shipping_rates, cost: 10)
      shipping_rate = build(:spree_shipping_rates, cost: 20)

      @estimator.send(:choose_default_shipping_rate, [lowest_rate, shipping_rate])

      expect(lowest_rate.selected).to be true
      expect(shipping_rate.selected).to be false
    end
  end
end
