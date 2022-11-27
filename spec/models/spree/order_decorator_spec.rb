require 'spec_helper'

describe OrderDecorator do
  # describe '#save_txt_file' do
  #   before :all do
  #     @australia = create(:country, name: 'Australia')
  #     @int_country = create(:country, name: 'United States')
  #     nsw = create(:state, country: @australia, name: 'nsw')
  #     @local_address = create(:ship_address, country: @australia, state: nsw)
  #     address = create(:address)
  #     @user = create(:spree_user, bill_address: address)
  #     Spree::Config.default_country_id = @australia.id
  #   end
  #
  #   it 'handles local orders' do
  #     local_order = create(:order, completed_at: DateTime.current, ship_address: @local_address,
  #                                  user: @user)
  #
  #     expect(local_order.save_txt_file).to be true
  #   end
  #
  #   it 'handles international orders' do
  #     int_state = create(:state, country: @int_country, name: 'Ohio')
  #     international_address = create(:ship_address, country: @int_country, state: int_state)
  #     international_order = create(:order, completed_at: DateTime.current,
  #                                          ship_address: international_address, user: @user)
  #
  #     expect(international_order.save_txt_file).to be true
  #   end
  # end

  describe '#refresh!' do
    before :all do
      @order = create(:spree_order)
    end

    it { expect(@order).to receive(:update_line_item_prices!) }
    it { expect(@order).to receive(:create_tax_charge!) }
    it { expect(@order).to receive(:update_with_updater!) }

    after do
      @order.refresh!
    end
  end

  # describe '#payment_detail_line' do
  #   before :all do
  #     user = create(:spree_user)
  #     @order = create(:shipped_order, user: user)
  #   end
  #
  #   it 'displays multiple payment methods as single string' do
  #     expect(@order.send(:payment_detail_line)).to eq('CREDITCARD 110.0')
  #   end
  #
  #   it 'omits invalid payments' do
  #     create(:payment, order: @order, state: :failed)
  #     create(:payment, order: @order, state: :invalid)
  #     create(:payment, order: @order, state: :void)
  #
  #     expect(@order.send(:payment_detail_line)).to eq('CREDITCARD 110.0')
  #   end
  # end

  # describe '#find_line_item_shipping_method_name' do
  #   it 'returns nil unless param is a Spree::LineItem' do
  #     order = create(:spree_order)
  #
  #     expect(order.find_line_item_shipping_method_name('string')).to be nil
  #   end
  #
  #   it 'returns blank string if no shipment present' do
  #     order = create(:spree_order_with_totals)
  #     line_item = order.line_items.first
  #
  #     expect(order.find_line_item_shipping_method_name(line_item)).to eq('')
  #   end
  #
  #   it 'returns shipping method name if shipment present' do
  #     order = create(:spree_order_with_line_items)
  #     line_item = order.line_items.first
  #
  #     expect(order.find_line_item_shipping_method_name(line_item)).to eq('UPS Ground')
  #   end
  # end
end
