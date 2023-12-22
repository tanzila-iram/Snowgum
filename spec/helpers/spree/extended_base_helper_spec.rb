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

  describe '#link_to_tracking' do
    it 'returns nil if no shipping_method and no tracking' do
      allow_any_instance_of(Spree::Shipment).to receive(:shipping_method).and_return(false)
      @shipment = create(:spree_shipment, tracking: nil)

      expect(helper.link_to_tracking(@shipment)).to be_nil
    end

    it 'returns links and non-links on their own line if tracking' do
      shipment = create(:spree_shipment, tracking: 'TEST_TRACKING|http://www.example.com')

      expect(helper.link_to_tracking(shipment)).
        to eq('TEST_TRACKING<br><a href="http://www.example.com">http://www.example.com</a>')
    end

    it 'handles tracking where no URL present' do
      shipment = create(:spree_shipment, tracking: 'TEST TRACKING')

      expect(helper.link_to_tracking(shipment)).to eq('TEST TRACKING')
    end

    it 'returns tracking_url if present' do
      allow_any_instance_of(Spree::Shipment).to receive(:tracking_url).and_return('http://www.example.com')
      shipment = create(:spree_shipment, tracking: nil)

      expect(helper.link_to_tracking(shipment)).
        to eq('<a href="http://www.example.com">http://www.example.com</a>')
    end
  end
end
