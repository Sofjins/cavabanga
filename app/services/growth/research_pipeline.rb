module Growth
  class ResearchPipeline
    def initialize(query, client: VoxLab::Client.new)
      @query = query
      @client = client
    end

    def call
      @query.running!

      results = @client.search_text(query: @query.topic)
      store_search_messages(results)
      group_ids = extract_group_ids(results)

      group_ids.each do |group_id|
        @query.discovered_groups.find_or_create_by!(vox_group_id: group_id)
      end

      harvest_groups
      profile_users_from_search(results)

      @query.update!(status: :completed, results_summary: {
        groups_found: group_ids.size,
        messages_found: Array(results["messages"]).size
      })
    rescue => e
      @query.update!(status: :failed, results_summary: { error: e.message })
      raise
    end

    private

    def extract_group_ids(results)
      Array(results["messages"])
        .filter_map { |r| r["group_id"] }
        .uniq
    end

    def store_search_messages(results)
      Array(results["messages"]).each do |msg|
        group = @query.discovered_groups.find_or_create_by!(vox_group_id: msg["group_id"])

        group.messages.find_or_initialize_by(vox_message_id: msg["id"]).tap do |m|
          m.content = msg["text"]
          m.posted_at = msg["date"]
          m.reaction_count = 0
          m.reply_count = 0
          m.engagement_score = estimate_engagement(msg["text"], msg["group_members_count"])
          m.metadata = msg
          m.save!
        end
      end
    end

    def profile_users_from_search(results)
      user_ids = Array(results["messages"])
        .filter_map { |r| r["user_id"] }
        .uniq
        .first(30)

      user_ids.each do |user_id|
        profile = MemberProfile.find_or_create_by!(vox_user_id: user_id)

        @query.discovered_groups.each do |group|
          group.group_member_links.find_or_create_by!(member_profile: profile)
        end

        Growth::MemberProfiler.new(profile, client: @client).call if profile.demographics.blank?
      end
    end

    def harvest_groups
      @query.discovered_groups.each do |group|
        Growth::GroupHarvester.new(group, client: @client).call
      end
    end

    def estimate_engagement(text, member_count)
      return 0.0 unless text.present?

      score = 0.0
      length = text.length
      score += [ length / 100.0, 10.0 ].min
      score += 5.0 if text.match?(/\*\*|__|```/)
      score += 3.0 if text.lines.count > 5
      score *= Math.log10([ member_count.to_i, 10 ].max)
      score.round(2)
    end
  end
end
