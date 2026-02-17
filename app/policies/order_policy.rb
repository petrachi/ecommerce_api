class OrderPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    user.admin? || user.manager? || record.user == user
  end

  def create?
    true
  end

  def update?
    user.admin? || user.manager?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.admin? || user.manager?
        scope.all
      else
        scope.where(user: user)
      end
    end
  end
end
