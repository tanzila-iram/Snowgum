require 'spec_helper'

describe Spree::Variant do
  describe '#price_in' do
    before :all do
      product = create(:product, member_price: 111.11, wholesale_price: 222.22)
      @variant = create(:variant, product: product)
    end

    it 'uses wholesale price if wholesale user' do
      user = create(:wholesale_user)

      expect(@variant.price_in('AUD', user).amount.to_s).to eq('222.22')
    end

    it 'uses member price if member user' do
      user = create(:member_user)

      expect(@variant.price_in('AUD', user).amount.to_s).to eq('111.11')
    end

    it 'uses wholesale price if wholesale user' do
      aud = create(:price, currency: 'AUD', amount: 33.33)
      usd = create(:price, currency: 'USD', amount: 44.44)
      @variant.prices << aud
      @variant.prices << usd

      expect(@variant.price_in('AUD').amount.to_s).to eq('33.33')
    end
  end

  describe '#option_value_colour' do
    it 'returns option value with "Colour" option type' do
      colour = create(:option_value, option_type: create(:option_type, name: 'Colour'))
      size = create(:option_value, option_type: create(:option_type, name: 'Size'))
      variant = create(:variant, option_values: [colour, size])

      expect(variant.option_value_colour).to eq(colour)
    end
  end
end
