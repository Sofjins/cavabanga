require "test_helper"

class Dashboard::AnalysesControllerTest < ActionDispatch::IntegrationTest
  test "show renders analysis" do
    query = ResearchQuery.create!(topic: "test", status: :completed)
    group = query.discovered_groups.create!(vox_group_id: 1, name: "Test")
    group.messages.create!(vox_message_id: 1, content: "test msg", engagement_score: 5.0, posted_at: Time.current)

    get dashboard_research_query_analysis_path(query)
    assert_response :success
  end
end
