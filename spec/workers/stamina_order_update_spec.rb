require 'rails_helper'

describe StaminaOrderUpdate do
  describe '#perform' do
    before do
      @ftp_double = double('ftp').as_null_object
      allow(Net::FTP).to receive(:open).with('test.com', 'test', 'test').and_yield(@ftp_double)

      @updates = 'spec/fixtures/files/mvi_updates/'
      ftp_options = { host: 'test.com', username: 'test', password: 'test',
        local_file_path: File.join(@updates, 'exportOrdUpdate.txt'),
        local_orders_path: 'spec/fixtures/files',
        updates_path: '/mvi_updates/' }
      allow_any_instance_of(StaminaFtpHelper).to receive(:ftp_options).and_return(ftp_options)
    end

    context 'successful process' do
      before do
        # Store a copy of fixture files so we can process the duplicate without losing the original
        export_file_path = "#{@updates}successfulExportOrdUpdate.txt"
        new_export_file_path = "#{@updates}exportOrdUpdate.txt"

        FileUtils.copy(export_file_path, new_export_file_path)

        @user = create(:spree_user, stamina_customer_number: '')
        order = create(:order, number: '2000006', user: @user)
        @shipment = create(:spree_shipment, order: order, state: 'ready')

        # Need to update as order number is pre-defined by spree now and override what we have on create
        order.update_columns(number: '2000006')

        @stamina_user = create(:spree_user, stamina_customer_number: '54321')
        stamina_order = create(:order, number: '2000007', user: @stamina_user)
        create(:spree_shipment, order: stamina_order, state: 'ready')

        # Need to update as order number is pre-defined by spree now and override what we have on create
        stamina_order.update_columns(number: '2000007')

        @worker = StaminaOrderUpdate.new
      end

      it 'updates/appends shipment tracking numbers, separated by colon' do
        @worker.perform
        expect(@shipment.reload.tracking).to eq('U10000|tracking_1|tracking_2')
      end

      it 'marks shipment as shipped' do
        @worker.perform
        expect(@shipment.reload.state).to eq('shipped')
      end

      it 'updates stamina customer ID if blank' do
        @worker.perform
        expect(@user.reload.stamina_customer_number).to eq('12345')
      end

      it 'leaves stamina customer ID if already set' do
        @worker.perform
        expect(@stamina_user.reload.stamina_customer_number).to eq('54321')
      end

      it 'delivers success email' do
        Timecop.freeze(2020, 1, 8, 12, 34, 56) do
          expect(OrderUpdateMailer).to receive(:process_success).
            with("#{@updates}success/exportOrdUpdate-20200108_123456.txt").and_call_original

          @worker.perform
        end
      end

      it 'cleans up afterward' do
        Timecop.freeze(2023, 3, 14, 11, 49, 00) do
          expect(File).to receive(:delete).with("#{@updates}success/exportOrdUpdate-20230314_114900.txt")
          expect(@ftp_double).to receive(:close)

          @worker.perform
        end
      end

      # Remove processed files
      after do
        FileUtils.remove(Dir.glob("#{(Rails.root + 'spec/fixtures/files/').to_s}mvi_updates/success/*"))
      end
    end

    context 'failed process' do
      before do
        # Store a copy of fixture files so we can process the duplicate without losing the original
        export_file_path = "#{@updates}failedExportOrdUpdate.txt"
        new_export_file_path = "#{@updates}exportOrdUpdate.txt"

        FileUtils.copy(export_file_path, new_export_file_path)

        user = create(:spree_user, stamina_customer_number: '')
        order = create(:order, number: '12345', shipments: [], user: user)

        # Need to update as order number is pre-defined by spree now and override what we have on create
        order.update_columns(number: '12345')

        @worker = StaminaOrderUpdate.new
      end

      it 'spits out errors for any exception' do
        expect {
          @worker.perform
        }.to output(/Exception: 67890,67890\*DEF,AUSTRALIA POST,24\/05\/2018,tracking_1,SGM-67890\n \| undefined method `user' for nil:NilClass\nDid you mean?  super | l:1\n\n/).to_stdout
      end

      it 'delivers failure email' do
        Timecop.freeze(2020, 1, 8, 12, 34, 56) do
          expect(OrderUpdateMailer).to receive(:process_fail).
            with("#{@updates}fail/exportOrdUpdate-20200108_123456.txt", [1]).and_call_original

          @worker.perform
        end
      end

      it 'cleans up afterward' do
        Timecop.freeze(2023, 3, 14, 11, 49, 00) do
          expect(File).to receive(:delete).with("#{@updates}fail/exportOrdUpdate-20230314_114900.txt")
          expect(@ftp_double).to receive(:close)

          @worker.perform
        end
      end

      # Remove processed files
      after do
        FileUtils.remove(Dir.glob("#{(Rails.root + 'spec/fixtures/files/').to_s}mvi_updates/fail/*"))
      end
    end
  end
end
