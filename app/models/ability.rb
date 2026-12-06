class Ability
  include CanCan::Ability

  def initialize(user)
    can :read, Space, status: "published"
    can :read, Review
    return if user.blank?

    if user.admin?
      can :manage, :all
      return
    end

    can %i[read create cancel checkout simulate_payment payment_success], Booking, customer_id: user.id
    can :create, Review
    can :destroy, Review, user_id: user.id

    return unless user.host?

    can :manage, Space, host_id: user.id
    can %i[read update], Booking, space: { host_id: user.id }
    can :read, :host_dashboard
  end
end
