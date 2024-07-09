module Spree
  module Emails
    OrderDecorator.class_eval do
      ##
      # Determines whether a store owner notification email should be sent for this order by checking three conditions:
      #   1. The store has a notification email address set
      #   2. A notification hasn't already been delivered for this order
      #   3. The order is not associated with a registered user (guest checkout)
      #
      # @return [Boolean] true if the notification email should be sent
      def deliver_store_owner_order_notification_email?
        store.new_order_notifications_email.present? && !store_owner_notification_delivered? && user.nil?
      end
    end
  end
end
