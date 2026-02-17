class OrderItemPolicy < ApplicationPolicy
  def create?
    order = record.order
    user.admin? || user.manager? || order.user == user
  end

  def destroy?
    order = record.order
    user.admin? || order.user == user
  end
end
