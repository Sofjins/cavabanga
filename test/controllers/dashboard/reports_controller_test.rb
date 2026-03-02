require "test_helper"

class Dashboard::ReportsControllerTest < ActionDispatch::IntegrationTest
  test "index renders" do
    get dashboard_reports_path
    assert_response :success
  end

  test "show renders report" do
    query = ResearchQuery.create!(topic: "test")
    report = query.analysis_reports.create!(
      report_type: "content_strategy",
      content: "## Strategy\n\nPost at 9am UTC daily.",
      data: { best_hour: 9, best_day: "Tuesday" }
    )
    get dashboard_report_path(report)
    assert_response :success
  end
end
