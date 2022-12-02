require 'rails_helper'

RSpec.describe Spree::Admin::GiftCardsController, type: [:controller, :spree_controller] do
  render_views

  before do
    user = FactoryBot.create(:spree_admin_user)
    sign_in(user)
  end

  describe 'GET #index' do
    it 'returns success' do
      get :index

      expect(controller.response).to be_successful
    end

    it 'filters gift cards' do
      create(:spree_gift_card, email: 'test@test.net', name: 'Test Name', note: 'test note',
                               original_value: 100)
      create(:spree_gift_card, email: 'test@test.com', name: 'Wrong Name', note: 'test note',
                               original_value: 100)
      create(:spree_gift_card, email: 'test@test.com', name: 'Test Name', note: 'wrong note',
                               original_value: 100)
      create(:spree_gift_card, email: 'test@test.com', name: 'Test Name', note: 'test note',
                               original_value: 10)
      gift_card = create(:spree_gift_card, email: 'test@test.com', name: 'Test Name',
                                           note: 'test note', original_value: 100)

      spree_get :index, q: { email_cont: 'com', name_cont: 'test', note_cont: 'test',
                             original_value_eq: 100 }

      expect(assigns(:gift_cards)).to match_array([gift_card])
    end

    it 'order of gift cards' do
      card1 = create(:spree_gift_card, email: 'test@test.com', name: 'Test Name', note: 'wrong note',
                                       original_value: 100)
      card2 = create(:spree_gift_card, email: 'test@test.com', name: 'Test Name', note: 'test note',
                                       original_value: 10)
      spree_get :index
      expect(assigns(:gift_cards)).to eq([card2, card1])
    end

    it 'response body should contain the correct date format' do
      card1 = create(:spree_gift_card, email: 'test@test.com', name: 'Test Name', note: 'wrong note',
                                       original_value: 100)
      spree_get :index
      expect(response.body).to include(card1.created_at.strftime('%Y-%m-%d %I:%M%p'))
    end
  end
end
