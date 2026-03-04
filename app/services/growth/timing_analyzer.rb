module Growth
  class TimingAnalyzer
    def initialize(query)
      @query = query
    end

    def call
      messages = Message.where(discovered_group: @query.discovered_groups).where.not(posted_at: nil)
      profiles = MemberProfile.joins(:group_member_links)
                              .where(group_member_links: { discovered_group: @query.discovered_groups })

      {
        posting_by_hour: messages.group("EXTRACT(HOUR FROM posted_at)::int").count.sort.to_h,
        posting_by_day: messages.group("EXTRACT(DOW FROM posted_at)::int").count.sort.to_h,
        engagement_by_hour: engagement_by_hour(messages),
        audience_active_hours: aggregate_hourly_activity(profiles),
        best_posting_windows: best_windows(messages)
      }
    end

    private

    def engagement_by_hour(messages)
      messages.group("EXTRACT(HOUR FROM posted_at)::int")
              .average(:engagement_score)
              .transform_values { |v| v&.round(2) }
              .sort.to_h
    end

    def aggregate_hourly_activity(profiles)
      hourly = Array.new(24, 0)
      profiles.where.not(activity_hourly: nil).pluck(:activity_hourly).each do |data|
        next unless data.is_a?(Hash) && data["activities"]
        Array(data["activities"]).each { |h| hourly[h["hour"].to_i] += h["count"].to_i if h["hour"] }
      end
      hourly.each_with_index.map { |count, hour| [ hour, count ] }.to_h
    end

    def best_windows(messages)
      by_hour = engagement_by_hour(messages)
      by_hour.sort_by { |_, v| -(v || 0) }.first(5).to_h
    end
  end
end
