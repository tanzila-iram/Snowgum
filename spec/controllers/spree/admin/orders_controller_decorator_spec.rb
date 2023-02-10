require 'rails_helper'

RSpec.describe Spree::Admin::OrdersController, type: :controller do
  render_views

  before do
    user = create(:spree_admin_user)
    sign_in(user)
  end

  describe '#generate_ftp_file' do
    before do
      @order = create(:spree_order)
    end

    context 'when order saves txt file successfully' do
      before do
        allow_any_instance_of(Spree::Order).to receive(:save_txt_file).and_return(true)
        spree_post :generate_ftp_file, id: @order.number
      end

      it 'redirects to edit order path' do
        expect(response).to redirect_to(edit_admin_order_path(@order))
      end

      it 'displays success message' do
        expect(flash[:success]).to eq('Generated FTP file for order')
      end
    end

    context 'when order fails to save txt file' do
      before do
        allow_any_instance_of(Spree::Order).to receive(:save_txt_file).and_return(false)
        spree_post :generate_ftp_file, id: @order.number
      end

      it 'redirects to edit order path' do
        expect(response).to redirect_to(edit_admin_order_path(@order))
      end

      it 'displays error message' do
        expect(flash[:error]).to eq('Generating FTP file failed')
      end
    end
  end

  describe '#ship_orders' do
    context 'when no items to ship are specified' do
      before do
        post :ship_orders, params: { to_ship: {} }
      end

      it 'displays error message' do
        expect(flash[:error]).to eq('Please specify at least one item to ship')
      end

      it 'redirects to admin orders path' do
        expect(response).to redirect_to(admin_orders_path)
      end
    end

    context 'when items to ship are specified' do
      before do
        allow(Spree::Order).to receive(:ship_items)
        post :ship_orders, params: { to_ship: { '1' => '2' } }
      end

      it 'calls the ship_items method on Spree::Order' do
        expect(Spree::Order).to have_received(:ship_items).with(['1'])
      end

      it 'redirects to admin orders path' do
        expect(response).to redirect_to(admin_orders_path)
      end
    end
  end
end
