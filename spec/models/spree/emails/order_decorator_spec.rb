require 'spec_helper'

RSpec.describe Spree::Emails::OrderDecorator, type: :model do
  describe '#deliver_store_owner_order_notification_email?' do
    context 'returns true' do
      it 'when new_order_notifications_email is set, notification not delivered and no user on the order' do
        store = create(:store, new_order_notifications_email: 'test@example.com')
        order = create(:spree_order, store: store, store_owner_notification_delivered: false, user: nil)

        expect(order.deliver_store_owner_order_notification_email?).to be true
      end
    end

    context 'returns false' do
      it 'when new_order_notifications_email is not set, notification not delivered or no user on the order' do
        store = create(:store, new_order_notifications_email: nil)
        @order = create(:spree_order, store: store, store_owner_notification_delivered: false, user: nil)
      end

      it 'when new_order_notifications_email is set, notification has been delivered or no user on the order' do
        store = create(:store, new_order_notifications_email: 'test@example.com')
        @order = create(:spree_order, store: store, store_owner_notification_delivered: true, user: nil)
      end

      it 'when new_order_notifications_email is set, notification not delivered or user present on the order' do
        store = create(:store, new_order_notifications_email: 'test@example.com')
        @order = create(:spree_order, store: store, store_owner_notification_delivered: false, user: create(:spree_user))
      end

      after do
        expect(@order.deliver_store_owner_order_notification_email?).to be false
      end
    end
  end
end
