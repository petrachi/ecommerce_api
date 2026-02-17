module Paginable
  extend ActiveSupport::Concern

  MAX_PER_PAGE = 30
  DEFAULT_PER_PAGE = 25

  private

  def paginate(scope)
    page = [params.fetch(:page, 1).to_i, 1].max
    per_page = [params.fetch(:per_page, DEFAULT_PER_PAGE).to_i, MAX_PER_PAGE].min
    per_page = DEFAULT_PER_PAGE if per_page < 1

    total_count = scope.count
    total_pages = (total_count.to_f / per_page).ceil

    records = scope.offset((page - 1) * per_page).limit(per_page)

    {
      records: records,
      pagination: {
        current_page: page,
        per_page: per_page,
        total_pages: total_pages,
        total_count: total_count
      }
    }
  end

  def render_collection(scope, serializer:)
    result = paginate(scope)
    render json: {
      data: ActiveModelSerializers::SerializableResource.new(
        result[:records],
        each_serializer: serializer
      ),
      pagination: result[:pagination]
    }
  end
end
