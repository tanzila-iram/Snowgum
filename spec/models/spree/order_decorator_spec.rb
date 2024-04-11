require 'spec_helper'

describe OrderDecorator do
  describe '#save_txt_file' do
    before :all do
      @australia = create(:country, name: 'Australia')
      @int_country = create(:country, name: 'United States')
      nsw = create(:state, country: @australia, name: 'nsw')
      @local_address = create(:ship_address, country: @australia, state: nsw)
      address = create(:address)
      @user = create(:spree_user, bill_address: address)
      Spree::Config.default_country_id = @australia.id
    end

    context 'FTP connection' do
      before do
        ENV['FTP_IP'] = 'test.com'
        ENV['FTP_USER'] = 'test'
        ENV['FTP_PASSWORD'] = 'test'
        @ftp_double = double('ftp').as_null_object
        allow(Net::FTP).to receive(:open).with('test.com', 'test', 'test').and_yield(@ftp_double)
      end

      context 'with local orders' do
        before :all do
          @order = create(:spree_order_with_line_items, completed_at: DateTime.current,
            ship_address: @local_address, user: @user)
        end

        it 'places file on FTP server' do
          out_file = instance_double(File)

          allow(File).to receive(:new).and_return(out_file)
          allow(File).to receive(:delete).with(out_file)
          allow(out_file).to receive(:puts)
          allow(out_file).to receive(:close)

          expect(@ftp_double).to receive(:puttextfile).with(out_file)

          @order.save_txt_file
        end

        it 'returns "true" after processed' do
          expect(@order.save_txt_file).to be true
        end
      end

      it 'handles international orders' do
        int_state = create(:state, country: @int_country, name: 'Ohio')
        international_address = create(:ship_address, country: @int_country, state: int_state)
        international_order = create(:spree_order_with_line_items, completed_at: DateTime.current,
          ship_address: international_address, user: @user)

        expect(international_order.save_txt_file).to be true
      end
    end

    it 'returns false if file does not get generated' do
      allow(File).to receive(:new).and_return(false)
      local_order = create(:spree_order_with_line_items, completed_at: DateTime.current,
        ship_address: @local_address, user: @user)

      expect(local_order.save_txt_file).to be false
    end
  end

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

  describe '#payment_detail_line' do
    before :all do
      user = create(:spree_user)
      @order = create(:shipped_order, user: user)
    end

    it 'displays multiple payment methods as single string' do
      create(:spree_check_payment, amount: 10, order: @order)

      expect(@order.send(:payment_detail_line)).to eq('CHECK 10.0, CREDITCARD 119.99')
    end

    it 'omits invalid payments' do
      create(:payment, order: @order, state: :failed)
      create(:payment, order: @order, state: :invalid)
      create(:payment, order: @order, state: :void)

      expect(@order.send(:payment_detail_line)).to eq('CREDITCARD 119.99')
    end
  end

  describe '#find_line_item_shipping_method_name' do
    it 'returns nil unless param is a Spree::LineItem' do
      order = create(:spree_order)

      expect(order.send(:find_line_item_shipping_method_name, 'string')).to be nil
    end

    it 'returns blank string if no shipment present' do
      order = create(:spree_order_with_totals)
      line_item = order.line_items.first

      expect(order.send(:find_line_item_shipping_method_name, line_item)).to eq('')
    end

    it 'returns shipping method name if shipment present' do
      order = create(:spree_order_with_line_items)
      line_item = order.line_items.first

      expect(order.send(:find_line_item_shipping_method_name, line_item)).to eq('UPS Ground')
    end
  end

  describe '#set_inspire_order' do
    before do
      @order = create(:spree_order, id: 123456)
    end

    it 'updates the order number with the correct value' do
      @order.send(:set_inspire_order)
      expect(@order.reload.number).to eq('6123456')
    end

    it 'does not update the order number if it is already set to the correct value' do
      @order.update(number: '6123456')
      expect { @order.send(:set_inspire_order) }.not_to change { @order.reload.number }
    end
  end


  describe '.ship_items' do
    it 'ships the items for the specified order IDs' do
      order1 = create(:spree_order, id: 123)
      order2 = create(:spree_order, id: 456)
      shipment1 = create(:shipment, order: order1, state: 'ready')
      shipment2 = create(:shipment, order: order2, state: 'pending')

      Spree::Order.ship_items([123, 456])

      expect(shipment1.reload.state).to eq('shipped')
      expect(shipment2.reload.state).to eq('pending')
    end
  end

  describe '#valid_promotion_ids' do
    it 'returns only an array of valid promotion IDs' do
      allow_any_instance_of(Spree::Adjustment).to receive(:update!).and_return(nil)
      allow_any_instance_of(Spree::PromotionAction).to receive(:compute_amount).and_return(1)

      no_source = create(:spree_adjustment, amount: 1, eligible: true, source: nil, source_type: 'Spree::PromotionAction')
      valid = create(:spree_adjustment, amount: 1, eligible: true, source: create(:promotion_action, promotion: create(:promotion, id: 123)))
      zero = create(:spree_adjustment, amount: 0, eligible: true, source: create(:promotion_action, promotion: create(:promotion, id: 456)))
      ineligible = create(:spree_adjustment, amount: 1, eligible: false, source: create(:promotion_action, promotion: create(:promotion, id: 798)))
      order = create(:spree_order, all_adjustments: [no_source, valid, zero, ineligible])

      expect(order.reload.valid_promotion_ids).to match_array([123])
    end
  end
end
