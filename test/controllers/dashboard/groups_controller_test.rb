require "test_helper"

class Dashboard::GroupsControllerTest < ActionDispatch::IntegrationTest
  test "show renders group details" do
    query = ResearchQuery.create!(topic: "test")
    group = query.discovered_groups.create!(vox_group_id: 123, name: "Test Group", member_count: 500)
    get dashboard_group_path(group)
    assert_response :success
  end

  test "show renders with messages" do
    query = ResearchQuery.create!(topic: "test")
    group = query.discovered_groups.create!(vox_group_id: 123, name: "Test", member_count: 100)
    group.messages.create!(vox_message_id: 1, content: "Hello world", engagement_score: 10.0, posted_at: Time.current)
    get dashboard_group_path(group)
    assert_response :success
  end
end
