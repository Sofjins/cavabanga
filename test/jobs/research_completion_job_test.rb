require "test_helper"

class ResearchCompletionJobTest < ActiveSupport::TestCase
  test "marks query as completed with summary" do
    query = ResearchQuery.create!(topic: "test", status: :running)
    group = query.discovered_groups.create!(vox_group_id: 1, name: "Test Group", member_count: 100)
    group.messages.create!(vox_message_id: 1, content: "test", engagement_score: 5.0, posted_at: Time.current)

    ResearchCompletionJob.perform_now(query.id)

    query.reload
    assert query.completed?
    assert_not_nil query.completed_at
    assert_equal 1, query.results_summary["groups_analyzed"]
  end
end
