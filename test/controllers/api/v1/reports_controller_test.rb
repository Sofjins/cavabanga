require "test_helper"

class Api::V1::ReportsControllerTest < ActionDispatch::IntegrationTest
  test "creates a report" do
    query = ResearchQuery.create!(topic: "test")

    post api_v1_reports_path, params: {
      research_query_id: query.id,
      report_type: "content_strategy",
      content: "## Strategy\n\nPost daily at 9am UTC",
      data: { best_hours: [ 9, 14, 18 ] }
    }, as: :json

    assert_response :created
    assert_equal 1, query.analysis_reports.count
    assert_equal "content_strategy", query.analysis_reports.first.report_type
  end

  test "returns 404 for invalid query" do
    post api_v1_reports_path, params: {
      research_query_id: 999999,
      report_type: "test",
      content: "test"
    }, as: :json

    assert_response :not_found
  end
end
