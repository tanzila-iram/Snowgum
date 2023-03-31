require 'spec_helper'

describe StaminaProductUpdate do
  describe '#perform' do
    before do
      @ftp_double = double('ftp').as_null_object
      allow(Net::FTP).to receive(:open).with('test.com', 'test', 'test').and_yield(@ftp_double)

      updates_path = 'spec/fixtures/files/mvi_updates'
      ftp_options = { host: 'test.com', username: 'test', password: 'test',
        local_file_path: File.join(Rails.root, updates_path, 'productQtysFile.txt'),
        updates_path: File.join(Rails.root, updates_path) }
      allow_any_instance_of(StaminaFtpHelper).to receive(:ftp_options).and_return(ftp_options)

      stock_location = create(:stock_location, admin_name: 'MDC')
      @variant_one = create(:variant, sku: '123', track_inventory: false)
      @variant_two = create(:variant, sku: '456', track_inventory: false)
      stock_location.stock_items.where(variant_id: @variant_one.id).first.adjust_count_on_hand(10)
      stock_location.stock_items.where(variant_id: @variant_two.id).first.adjust_count_on_hand(20)
      @worker = StaminaProductUpdate.new
    end

    it 'sets track_inventory to "true"' do
      @worker.perform
      expect(@variant_one.reload.track_inventory).to be true
      expect(@variant_two.reload.track_inventory).to be true
    end

    it 'increases count on hand if new quantity is more than old quantity' do
      expect(@variant_one.stock_items.sum(:count_on_hand)).to eq(10)
      @worker.perform
      expect(@variant_one.stock_items.sum(:count_on_hand)).to eq(11)
    end

    it 'decreases count on hand if new quantity is less than old quantity' do
      expect(@variant_two.stock_items.sum(:count_on_hand)).to eq(20)
      @worker.perform
      expect(@variant_two.stock_items.sum(:count_on_hand)).to eq(19)
    end

    it 'spits out errors for any exception' do
      allow_any_instance_of(Spree::Variant).to receive(:stock_items).and_return(nil)

      expect {
        @worker.perform
      }.to output("Exception: 123,11\n | undefined method `first_or_create' for nil:NilClass\n\nException: 456,19\n | undefined method `first_or_create' for nil:NilClass\n\n").to_stdout
    end

    it 'closes FTP up afterward' do
      expect(@ftp_double).to receive(:close)

      @worker.perform
    end
  end
end
