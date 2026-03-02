require "test_helper"

class Growth::ContentAnalyzerTest < ActiveSupport::TestCase
  test "returns analysis hash with expected keys" do
    query = ResearchQuery.create!(topic: "test")
    group = query.discovered_groups.create!(vox_group_id: 1)
    group.messages.create!(vox_message_id: 1, content: "AI wellness apps", engagement_score: 10.0, posted_at: Time.current)

    result = Growth::ContentAnalyzer.new(query).call

    assert result.key?(:high_engagement_messages)
    assert result.key?(:top_words)
    assert result.key?(:total_messages)
    assert_equal 1, result[:total_messages]
  end
end
