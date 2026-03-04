module Growth
  class GroupHarvester
    # Ensure VoxLab error classes are loaded
    VoxLab::Client

    def initialize(group, client: VoxLab::Client.new)
      @group = group
      @client = client
    end

    def call
      harvest_metadata
      harvest_messages
      harvest_ai_analytics
    end

    private

    def harvest_metadata
      data = @client.group(@group.vox_group_id)
      @group.update!(
        name: data["name"],
        description: data["about"],
        member_count: data["members_count"],
        group_type: data["type"],
        metadata: data
      )
    end

    def harvest_messages
      data = @client.group_messages(@group.vox_group_id,
        messages_limit: 100, messages_min: 0, members_min: 0)
      Array(data["posts"]).each_with_index do |text, idx|
        next unless text.is_a?(String) && text.present?

        @group.messages.find_or_initialize_by(
          vox_message_id: "#{@group.vox_group_id}_post_#{idx}"
        ).tap do |m|
          m.content = text
          m.engagement_score = estimate_engagement(text)
          m.metadata = { source: "group_messages" }
          m.save!
        end
      end
    rescue VoxLab::ApiError
      # group_messages may not be available for all groups
    end

    def estimate_engagement(text)
      return 0.0 unless text.present?

      score = 0.0
      length = text.length
      score += [ length / 100.0, 10.0 ].min
      score += 5.0 if text.match?(/\*\*|__|```/)
      score += 3.0 if text.lines.count > 5
      score *= Math.log10([ @group.member_count.to_i, 10 ].max)
      score.round(2)
    end

    def harvest_ai_analytics
      data = @client.ai_analytics("GROUP", @group.vox_group_id)
      @group.update!(metadata: (@group.metadata || {}).merge("ai_analytics" => data))
    rescue VoxLab::ApiError
      # AI analytics may not be available for all groups
    end
  end
end
