class CategoryPolicy < ApplicationPolicy
  # index? and show? => true (inherited)
  # create? and update? => admin or manager (inherited)
  # destroy? => admin only (inherited)
end
