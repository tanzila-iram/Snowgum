class AbilityDecorator
  include CanCan::Ability

  def initialize(user)
    cannot :read, Spree::Product, member_only: true
    cannot :index, Spree::Product, member_only: true
    cannot :read, Spree::Product, wholesale_only: true
    cannot :index, Spree::Product, wholesale_only: true

    if user.respond_to?(:has_spree_role?) && user.has_spree_role?('user')
      can :read, Spree::Product, member_only: true
      can :index, Spree::Product, member_only: true
    end

    if user.is_wholesaler?
      can :read, Spree::Product, wholesale_only: true
      can :index, Spree::Product, wholesale_only: true
    end

    if user.respond_to?(:has_spree_role?) && user.has_spree_role?('admin')
      can :manage, :all
    end
  end
end

Spree::Ability.register_ability(AbilityDecorator)
