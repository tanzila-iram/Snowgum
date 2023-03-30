class UserSerializer < Spree::V2::Storefront::UserSerializer
  attribute :first_name
  attribute :last_name
  attribute :stamina_customer_number
end
