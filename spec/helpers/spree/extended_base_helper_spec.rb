require 'rails_helper'

describe Spree::ExtendedBaseHelper do
  describe '#variant_options' do
    it 'returns formatted option value name' do
      c = create(:option_type, presentation: 'Colour')
      colour = create(:option_value, presentation: 'C', option_type: c)
      s = create(:option_type, presentation: 'Size')
      size = create(:option_value, presentation: 'S', option_type: s)
      variant = create(:variant, option_values: [size, colour])

      expect(helper.variant_options(variant.reload)).to eq('Colour: C, Size: S')
    end
  end
end
