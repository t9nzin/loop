class JikanApiService
  BASE_URL = "https://api.jikan.moe/v4"
  RATE_LIMIT_DELAY = 0.35 # 350ms between requests (under 3/sec limit)

  def initialize
    @last_request_time = Time.now
  end

  # Fetch paginated list of anime
  # Returns hash with 'data' array and 'pagination' info
  def fetch_anime_list(page: 1, limit: 25)
    rate_limit!

    url = "#{BASE_URL}/top/anime?page=#{page}&limit=#{limit}"
    response = Faraday.get(url)

    if response.success?
      JSON.parse(response.body)
    else
      Rails.logger.error "Jikan API error: #{response.status} - #{response.body}"
      nil
    end
  rescue Faraday::Error => e
    Rails.logger.error "Jikan API request failed: #{e.message}"
    nil
  end

  # Fetch single anime by MAL ID (if needed for details)
  def fetch_anime_by_id(mal_id)
    rate_limit!

    url = "#{BASE_URL}/anime/#{mal_id}"
    response = Faraday.get(url)

    if response.success?
      JSON.parse(response.body)["data"]
    else
      Rails.logger.error "Jikan API error for anime #{mal_id}: #{response.status}"
      nil
    end
  rescue Faraday::Error => e
    Rails.logger.error "Jikan API request failed for anime #{mal_id}: #{e.message}"
    nil
  end

  private

  # Ensure we don't exceed rate limits (3 requests/second)
  def rate_limit!
    elapsed = Time.now - @last_request_time
    sleep(RATE_LIMIT_DELAY - elapsed) if elapsed < RATE_LIMIT_DELAY
    @last_request_time = Time.now
  end
end
