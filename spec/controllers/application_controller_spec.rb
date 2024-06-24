require 'rails_helper'

RSpec.describe ApplicationController, type: :controller do
  describe '#append_info_to_payload' do
    before do
      @payload = {}

      order = create(:spree_order, id: 123456)
      user = create(:spree_user, id: 12345, email: 'test@example.com', first_name: 'Test', last_name: 'Name')

      allow(Rails.env).to receive(:production?).and_return(true)
      allow(controller).to receive(:spree_current_order).and_return(order)
      allow(controller).to receive(:try_spree_current_user).and_return(user)
      allow(controller.request).to receive(:filtered_parameters).and_return({ my_param: 'my_value' })
      allow(controller.request).to receive(:referer).and_return('http://example.com')
      allow(controller.request).to receive(:user_agent).and_return('Mozilla/5.0')
      allow(controller.request).to receive(:remote_ip).and_return('127.0.0.1')

      controller.send(:append_info_to_payload, @payload)
    end

    it { expect(@payload[:current_order]).to eq('6123456') }
    it { expect(@payload[:current_user]).to eq('ID: 12345 - test@example.com - NAME, Test') }
    it { expect(@payload[:filtered_parameters]).to eq({ my_param: 'my_value' }) }
    it { expect(@payload[:referer]).to eq('http://example.com') }
    it { expect(@payload[:user_agent]).to eq('Mozilla/5.0') }
    it { expect(@payload[:user_ip]).to eq('127.0.0.1') }
  end
end
