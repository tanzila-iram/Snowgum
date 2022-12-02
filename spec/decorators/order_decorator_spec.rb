require 'spec_helper'

describe OrderDecorator do
  describe '#address_lines' do
    before :all do
      new_zealand = build_stubbed(:country, name: 'New Zealand')
      auckland = build_stubbed(:state, abbr: 'ACL')
      bill_address = build_stubbed(:bill_address, firstname: 'John', lastname: 'Smith', state: auckland,
                                                  country: new_zealand)

      australia = build_stubbed(:country, name: 'Australia')
      nsw = build_stubbed(:state, abbr: 'NSW')
      ship_address = build_stubbed(:ship_address, address1: 'Level 4', address2: '111 Gawler Place',
                                                  firstname: 'Jane', lastname: 'Brown', state: nsw, country: australia)

      order = build_stubbed(:spree_order, billing_address: bill_address, shipping_address: ship_address)
      @decorated_order = OrderDecorator.decorate(order)
    end

    scenario { expect(@decorated_order.address_lines).to eq('Level 4, 111 Gawler Place') }
    scenario { expect(@decorated_order.billing_name).to eq('John Smith') }
    scenario { expect(@decorated_order.shipping_name).to eq('Jane Brown') }
    scenario { expect(@decorated_order.shipping_state_country).to eq('NSW Australia') }
    scenario { expect(@decorated_order.billing_state_country).to eq('ACL New Zealand') }
    scenario { expect(@decorated_order.invoice_name).to eq('Brown, Jane') }
  end
end
