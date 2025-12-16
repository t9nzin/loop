module ApplicationHelper
  def show_search_bar?
    controller_name == "animes" && %w[index genre search].include?(action_name)
  end

  def genres
    Rails.application.config.app_settings[:genres]
  end

  def background_image
    case
    when controller_name == "pages" && action_name == "landing"
      "landing-bg copy.png"
    when controller_name == "registrations" || controller_name == "sessions"
      "main-background.jpg"
    else
      "background.png"
    end
  end

  def show_navigation?
    return false if controller_name == "pages" && action_name == "landing"
    return false if controller_name == "registrations" && %w[new create].include?(action_name)
    return false if controller_name == "sessions" && %w[new create].include?(action_name)
    true
  end

  def full_width_layout?
    controller_name == "pages" && action_name == "landing"
  end

  def form_input_classes
    "w-full border border-gray-300 rounded-lg px-4 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent text-white bg-transparent placeholder-white/50"
  end

  def pagy_nav(pagy)
    return "" if pagy.pages <= 1

    html = %(<nav class="pagy-nav flex justify-center gap-2 my-8" role="navigation">)

    # previous button
    if pagy.prev
      html << link_to("← Prev", url_for(request.query_parameters.merge(page: pagy.prev)), class: "glass-button px-4 py-2 rounded-lg text-white hover:bg-white/30 transition-all")
    else
      html << %(<span class="px-4 py-2 rounded-lg text-white/30 cursor-not-allowed">← Prev</span>)
    end

    # page numbers
    pagy.series.each do |item|
      case item
      when Integer
        if item == pagy.page
          html << %(<span class="glass-button px-4 py-2 rounded-lg text-blue-500 bg-white/20 font-semibold">#{item}</span>)
        else
          html << link_to(item, url_for(request.query_parameters.merge(page: item)), class: "glass-button px-4 py-2 rounded-lg text-white hover:bg-white/30 transition-all")
        end
      when String
        html << %(<span class="px-4 py-2 text-white/50">#{item}</span>)
      end
    end

    # next button
    if pagy.next
      html << link_to("Next →", url_for(request.query_parameters.merge(page: pagy.next)), class: "glass-button px-4 py-2 rounded-lg text-white hover:bg-white/30 transition-all")
    else
      html << %(<span class="px-4 py-2 rounded-lg text-white/30 cursor-not-allowed">Next →</span>)
    end

    html << %(</nav>)
    html.html_safe
  end
end
