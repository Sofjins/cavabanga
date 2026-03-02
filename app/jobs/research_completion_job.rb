class ResearchCompletionJob < ApplicationJob
  queue_as :default

  def perform(research_query_id)
    query = ResearchQuery.find(research_query_id)

    summary = build_summary(query)
    query.update!(status: :completed, results_summary: summary, completed_at: Time.current)
  end

  private

  def build_summary(query)
    groups = query.discovered_groups
    messages = Message.where(discovered_group: groups)
    profiles = MemberProfile.joins(:group_member_links)
                            .where(group_member_links: { discovered_group: groups })

    {
      groups_analyzed: groups.count,
      total_messages: messages.count,
      total_members_profiled: profiles.count,
      top_group: groups.by_engagement.first&.name,
      avg_engagement: messages.average(:engagement_score)&.round(2),
      bot_percentage: profiles.any? ? (profiles.bots.count.to_f / profiles.count * 100).round(1) : 0
    }
  end
end
