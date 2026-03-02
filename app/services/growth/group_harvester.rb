module Growth
  class GroupHarvester
    MEMBER_SAMPLE_SIZE = 50

    # Ensure VoxLab error classes are loaded
    VoxLab::Client

    def initialize(group, client: VoxLab::Client.new)
      @group = group
      @client = client
    end

    def call
      harvest_metadata
      harvest_messages
      harvest_members
      harvest_ai_analytics
    end

    private

    def harvest_metadata
      data = @client.group(@group.vox_group_id)
      @group.update!(
        name: data["name"],
        description: data["description"],
        member_count: data["members_count"],
        group_type: data["type"],
        metadata: data
      )
    end

    def harvest_messages
      data = @client.group_messages(@group.vox_group_id)
      Array(data["messages"]).each do |msg|
        @group.messages.find_or_initialize_by(vox_message_id: msg["id"]).tap do |m|
          m.content = msg["text"]
          m.posted_at = msg["date"]
          m.reaction_count = msg["reactions_count"].to_i
          m.reply_count = msg["replies_count"].to_i
          m.engagement_score = calculate_engagement(msg)
          m.metadata = msg
          m.save!
        end
      end

      harvest_reactions_for_top_messages
    end

    def harvest_reactions_for_top_messages
      @group.messages.by_engagement.limit(10).each do |message|
        data = @client.post_reactions(@group.vox_group_id, message.vox_message_id)
        store_reactions(message, data)
      rescue VoxLab::ApiError
        next
      end
    end

    def store_reactions(message, data)
      return unless data.is_a?(Hash)

      Array(data["reactions"]).each do |reaction|
        message.reactions.find_or_initialize_by(emoji: reaction["emoji"]).tap do |r|
          r.count = reaction["count"].to_i
          r.time_series = reaction["time_series"]
          r.save!
        end
      end
    end

    def harvest_members
      data = @client.group_members(@group.vox_group_id)
      members = Array(data["members"]).first(MEMBER_SAMPLE_SIZE)

      members.each do |member_data|
        user_id = member_data["user_id"]
        next unless user_id

        profile = MemberProfile.find_or_create_by!(vox_user_id: user_id)
        @group.group_member_links.find_or_create_by!(member_profile: profile)

        MemberProfileJob.perform_later(profile.id) if profile.demographics.blank?
      end
    end

    def harvest_ai_analytics
      data = @client.ai_analytics("group", @group.vox_group_id)
      @group.update!(metadata: (@group.metadata || {}).merge("ai_analytics" => data))
    rescue VoxLab::ApiError
      # AI analytics may not be available for all groups
    end

    def calculate_engagement(msg)
      reactions = msg["reactions_count"].to_i
      replies = msg["replies_count"].to_i
      (reactions * 1.0) + (replies * 2.0)
    end
  end
end
