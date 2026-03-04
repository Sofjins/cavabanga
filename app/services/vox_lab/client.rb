module VoxLab
  class Client
    BASE_URL = ENV.fetch("VOX_LAB_API_URL", "https://api.vox-lab.com")
    API_KEY = ENV.fetch("VOX_LAB_API_KEY")

    def initialize(api_key: API_KEY, base_url: BASE_URL)
      @connection = Faraday.new(url: base_url) do |f|
        f.request :json
        f.response :json
        f.headers["Authorization"] = "Bearer #{api_key}"
        f.options.timeout = 120
        f.options.open_timeout = 10
      end
    end

    # Health
    def ping
      @connection.get("/ping").body
    end

    # Users
    def user_profile(user_id)
      get("/users/#{user_id}/profile")
    end

    def user_compact(user_id)
      get("/users/#{user_id}/compact")
    end

    def user_activity_hourly(user_id)
      get("/users/#{user_id}/activity/hourly")
    end

    def user_activity_weekly(user_id)
      get("/users/#{user_id}/activity/weekly")
    end

    def user_activity_total(user_id)
      get("/users/#{user_id}/activity/total")
    end

    def user_language(user_id)
      get("/users/#{user_id}/language")
    end

    def user_gender(user_id)
      get("/users/#{user_id}/gender")
    end

    def user_locations(user_id)
      get("/users/#{user_id}/locations")
    end

    def user_age(user_id)
      get("/users/#{user_id}/age")
    end

    def user_gifts(user_id)
      get("/users/#{user_id}/gifts")
    end

    def user_names(user_id)
      get("/users/#{user_id}/names")
    end

    def user_stars_rating(user_id)
      get("/users/#{user_id}/stars_rating")
    end

    def user_first_message_date(user_id)
      get("/users/#{user_id}/first_message_date")
    end

    def user_registration(user_id)
      get("/users/#{user_id}/registration")
    end

    def user_id_by_username(username)
      get("/users/username/#{username}")
    end

    # Groups
    def group(group_id)
      get("/groups/#{group_id}")
    end

    def group_members(group_id)
      get("/groups/#{group_id}/members")
    end

    def group_messages(group_id, params = {})
      get("/groups/#{group_id}/messages", params)
    end

    def post_reactions(group_id, post_id)
      get("/groups/#{group_id}/posts/#{post_id}/reactions")
    end

    # AI Analytics
    def ai_analytics(subject, subject_id)
      get("/ai_analytics/#{subject}/#{subject_id}")
    end

    def custom_report(subject, subject_id)
      get("/ai_analytics/custom/#{subject}/#{subject_id}")
    end

    def cosine_similarity(subject, id1, id2)
      get("/ai_analytics/#{subject}/cosine_similarity/#{id1}/#{id2}")
    end

    # Reports
    def user_report(user_id)
      get("/reports/user/#{user_id}")
    end

    # Search
    def search_users_ai(params = {})
      get("/search/ai/users", params)
    end

    def search_raw(subject, params = {})
      get("/search/ai/raw/#{subject}", params)
    end

    def search_text(params = {})
      get("/search/text", params)
    end

    def search_users_by_activity(params = {})
      get("/search/ai/users/activity", params)
    end

    # Trackers
    def tracker_messages(tracker_name)
      get("/trackers/#{tracker_name}/messages")
    end

    def tracker_reactions(tracker_name)
      get("/trackers/#{tracker_name}/reactions")
    end

    def tracker_stickers(tracker_name)
      get("/trackers/#{tracker_name}/stickers")
    end

    # Stickers
    def sticker_usage(sticker_pack_ids:, user_ids:)
      post("/stickers/usage", { sticker_pack_ids: sticker_pack_ids, user_ids: user_ids })
    end

    def sticker_usage_by_regex(sticker_pack_regex:, user_ids:, page: nil)
      body = { sticker_pack_regex: sticker_pack_regex, user_ids: user_ids }
      body[:sticker_pack_batch_page] = page if page
      post("/stickers/usage/by_regex", body)
    end

    def sticker_stats(sticker_packs_ids: nil, stickers_ids: nil)
      body = {}
      body[:sticker_packs_ids] = sticker_packs_ids if sticker_packs_ids
      body[:stickers_ids] = stickers_ids if stickers_ids
      post("/stickers/usage/stats", body)
    end

    # Reporter
    def reporter_users
      get("/reporter/users")
    end

    def reporter_status
      get("/reporter/status")
    end

    # Admin
    def insert_messages(messages)
      post("/admin/messages/insert", messages)
    end

    def insert_users(users)
      post("/admin/users/insert", users)
    end

    def insert_groups(groups)
      post("/admin/groups/insert", groups)
    end

    private

    def get(path, params = {})
      response = @connection.get(path, params)
      handle_response(response)
    end

    def post(path, body = nil)
      response = @connection.post(path, body)
      handle_response(response)
    end

    def handle_response(response)
      case response.status
      when 200..299
        response.body
      when 422
        raise ValidationError.new(response.body)
      when 401, 403
        raise AuthenticationError.new(response.body)
      else
        raise ApiError.new(response.status, response.body)
      end
    end
  end

  class ApiError < StandardError
    attr_reader :status, :body

    def initialize(status, body)
      @status = status
      @body = body
      super("VOX-LAB API error #{status}: #{body}")
    end
  end

  class ValidationError < ApiError
    def initialize(body)
      super(422, body)
    end
  end

  class AuthenticationError < ApiError
    def initialize(body)
      super(401, body)
    end
  end
end
