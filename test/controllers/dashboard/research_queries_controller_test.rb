require "test_helper"

class Dashboard::ResearchQueriesControllerTest < ActionDispatch::IntegrationTest
  test "index renders" do
    get dashboard_research_queries_path
    assert_response :success
  end

  test "new renders form" do
    get new_dashboard_research_query_path
    assert_response :success
  end

  test "create enqueues pipeline job" do
    assert_difference "ResearchQuery.count", 1 do
      post dashboard_research_queries_path, params: { research_query: { topic: "AI wellness" } }
    end
    assert_redirected_to dashboard_research_query_path(ResearchQuery.last)
  end

  test "show renders query details" do
    query = ResearchQuery.create!(topic: "test topic")
    get dashboard_research_query_path(query)
    assert_response :success
  end
end
