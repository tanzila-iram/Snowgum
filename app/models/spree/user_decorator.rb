##
# Extends Spree's User class
module Spree
  User.class_eval do
    validates_presence_of :first_name, :last_name
    validates_length_of :first_name, :last_name, maximum: 255

    after_create { spree_roles << Spree::Role.find_or_create_by!(name: :user) }

    default_scope { order(:last_name, :first_name) }

    ##
    # Concatenates the last name in uppercase to the first name
    # @return (String)
    def full_name
      "#{last_name.try(:upcase)}, #{first_name.titleize}"
    end

    ##
    # Determine if user is a wholesaler
    # @return (Boolean)
    def is_wholesaler?
      self.has_spree_role?('wholesaler')
    end

    ##
    # Determine if user is a wholesaler
    # @return (Boolean)
    def is_member?
      self.has_spree_role?('user') || self.has_spree_role?('admin')
    end

    ##
    # Formatted string for log output
    # @return (String)
    def to_log_string
      "ID: #{id} - #{email} - #{full_name}"
    end
  end
end
