require "test_helper"

class Growth::ResearchPipelineTest < ActiveSupport::TestCase
  setup do
    @query = ResearchQuery.create!(topic: "AI wellness")
  end

  test "sets query to running" do
    stub_client = stub_search_text_client({ "results" => [] })

    Growth::ResearchPipeline.new(@query, client: stub_client).call

    assert @query.reload.running? || @query.reload.completed?
  end

  test "creates discovered groups from search results" do
    search_results = {
      "results" => [
        { "group_id" => 123, "text" => "wellness tip" },
        { "group_id" => 456, "text" => "AI health" },
        { "group_id" => 123, "text" => "another from same group" }
      ]
    }

    stub_client = stub_search_text_client(search_results)

    Growth::ResearchPipeline.new(@query, client: stub_client).call

    assert_equal 2, @query.discovered_groups.count
  end

  private

  def stub_search_text_client(return_value)
    Struct.new(:return_value) do
      def search_text(params = {})
        return_value
      end
    end.new(return_value)
  end
end
