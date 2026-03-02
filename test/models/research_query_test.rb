require "test_helper"

class ResearchQueryTest < ActiveSupport::TestCase
  test "valid with topic" do
    query = ResearchQuery.new(topic: "AI wellness")
    assert query.valid?
  end

  test "invalid without topic" do
    query = ResearchQuery.new(topic: nil)
    assert_not query.valid?
  end

  test "default status is pending" do
    query = ResearchQuery.create!(topic: "test")
    assert_equal "pending", query.status
  end

  test "has many discovered groups" do
    assert_respond_to ResearchQuery.new, :discovered_groups
  end

  test "has many analysis reports" do
    assert_respond_to ResearchQuery.new, :analysis_reports
  end
end
