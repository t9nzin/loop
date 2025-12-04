require 'ostruct'

class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  def after_sign_in_path_for(resource)
    home_path
  end

  # custom build pagination system
  def pagy(collection, items: 20)
    page = (params[:page] || 1).to_i
    page = 1 if page < 1

    count = collection.count
    pages = (count.to_f / items).ceil
    page = pages if page > pages && pages > 0

    offset = (page - 1) * items
    records = collection.limit(items).offset(offset)

    pagy_obj = OpenStruct.new(
      page: page,
      pages: pages,
      count: count,
      items: items,
      prev: page > 1 ? page - 1 : nil,
      next: page < pages ? page + 1 : nil,
      series: build_series(page, pages)
    )

    [pagy_obj, records]
  end

  private

  def build_series(current, total)
    return [] if total <= 1

    series = []

    # Always show first page
    series << 1

    # Calculate range around current page
    range_start = [current - 2, 2].max
    range_end = [current + 2, total - 1].min

    # Add gap if needed
    series << "..." if range_start > 2

    # Add pages around current
    (range_start..range_end).each { |i| series << i }

    # Add gap if needed
    series << "..." if range_end < total - 1

    # Always show last page if there is more than 1 page
    series << total if total > 1

    series.uniq
  end
end
