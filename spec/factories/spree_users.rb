# Taken from spree_core-3.1.0/lib/spree/testing_support/factories/user_factory.rb
# Amended to suit our requirements

FactoryBot.define do
  factory :spree_user, class: 'Spree::User' do
    email { generate(:random_email) }
    login { email }
    password { 'secret' }
    password_confirmation { password }
    authentication_token { generate(:user_authentication_token) } if Spree.user_class.attribute_method? :authentication_token
    first_name { 'Spree' }
    last_name { 'User' }

    factory :member_user do
      spree_roles { [Spree::Role.find_or_create_by!(name: :user)] }
    end

    factory :wholesale_user do
      spree_roles { [Spree::Role.find_or_create_by!(name: :wholesaler)] }
    end

    factory :spree_admin_user do
      spree_roles { [Spree::Role.find_or_create_by!(name: :admin)] }
    end
  end
end
