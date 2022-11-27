##
# Extend Spree's Address class
module Spree
  Address.class_eval do
    Spree::Address::EXCLUDED_KEYS_FOR_COMPARISON << 'billing_changed_at'

    before_save :check_changed

    has_one :billing_user, class_name: 'Spree::User', foreign_key: :bill_address_id

    validates_length_of :address1, maximum: 30
    validates_length_of :address2, maximum: 30

    private

      def check_changed
        if self.id == billing_user&.bill_address_id
          fields = %w(address1 address2 city state_id zipcode country_id)
          changes = self.changes.keys

          self.billing_changed_at = DateTime.now if (fields & changes).any?
        end
      end
  end
end
