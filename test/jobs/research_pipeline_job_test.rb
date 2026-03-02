require "test_helper"

class ResearchPipelineJobTest < ActiveSupport::TestCase
  test "enqueues without error" do
    query = ResearchQuery.create!(topic: "test")
    assert_nothing_raised do
      ResearchPipelineJob.perform_later(query.id)
    end
  end
end
