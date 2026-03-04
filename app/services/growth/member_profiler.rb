module Growth
  class MemberProfiler
    # Ensure VoxLab error classes are loaded
    VoxLab::Client

    def initialize(profile, client: VoxLab::Client.new)
      @profile = profile
      @client = client
    end

    def call
      fetch_report
      fetch_activity
      fetch_first_message
    rescue VoxLab::ApiError => e
      Rails.logger.warn "MemberProfiler failed for #{@profile.vox_user_id}: #{e.message}"
    end

    private

    def fetch_report
      data = @client.user_report(@profile.vox_user_id)
      @profile.update!(
        demographics: {
          sex: data["sex"],
          language: data["language"],
          age_range: data["age_range"],
          locations: data["locations"],
          occupation: data["occupation"],
          income_range: data["income_range"]
        },
        interests: data["interests"],
        beliefs: {
          raw: data["beliefs"],
          left_right: data["left_right"],
          authoritarian_libertarian: data["authoritarian_libertarian"]
        },
        is_bot: data["is_bot"] || false
      )
    end

    def fetch_activity
      hourly = @client.user_activity_hourly(@profile.vox_user_id)
      weekly = @client.user_activity_weekly(@profile.vox_user_id)
      @profile.update!(
        activity_hourly: hourly,
        activity_weekly: weekly
      )
    end

    def fetch_first_message
      data = @client.user_first_message_date(@profile.vox_user_id)
      @profile.update!(first_message_date: data["first_message_date"])
    rescue VoxLab::ApiError
      # Not all users have first message date
    end
  end
end
