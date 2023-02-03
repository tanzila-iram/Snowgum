describe StaminaOrderGenerator do
  describe '#perform' do
    before :all do
      @complete_order = create(:spree_order, state: 'complete', payment_state: 'paid',
        ftp_generated: false, ftp_generated_at: nil)
      @other_order = create(:spree_order, state: 'cart', payment_state: 'balance_due',
        ftp_generated: false, ftp_generated_at: nil)
    end

    it 'updates the ftp_generated and ftp_generated_at attributes of the correct orders' do
      allow_any_instance_of(Spree::Order).to receive(:save_txt_file).and_return(true)

      StaminaOrderGenerator.new.perform
      @complete_order.reload
      @other_order.reload

      expect(@complete_order.ftp_generated).to be true
      expect(@complete_order.ftp_generated_at).to be_present
      expect(@other_order.ftp_generated).to be false
    end

    context 'orders not updated' do
      it "ignores orders that don't generate a text file" do
        allow_any_instance_of(Spree::Order).to receive(:save_txt_file).and_return(false)
      end

      it 'ignores orders that cannot be processed' do
        allow_any_instance_of(Spree::Order).to receive(:save_txt_file).and_raise(StandardError)
      end

      after :all do
        StaminaOrderGenerator.new.perform
        @complete_order.reload
        @other_order.reload

        expect(@complete_order.ftp_generated).to be false
        expect(@complete_order.ftp_generated_at).to be_nil
      end
    end
  end
end
