module Paginatable
  extend ActiveSupport::Concern

  private

  def pagy_with_having_support(scope, limit: Pagy::DEFAULT[:limit])
    if scope.having_clause.present?
      total = Space.from(scope.except(:order, :includes, :limit, :offset), :sub_spaces).count
      pagy(scope, limit: limit, count: total)
    else
      pagy(scope, limit: limit)
    end
  end
end
