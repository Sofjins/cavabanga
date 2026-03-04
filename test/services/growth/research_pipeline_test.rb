require "test_helper"

class Growth::ResearchPipelineTest < ActiveSupport::TestCase
  setup do
    @query = ResearchQuery.create!(topic: "AI wellness")
  end

  test "sets query to running" do
    stub_client = build_pipeline_client({ "messages" => [] })

    Growth::ResearchPipeline.new(@query, client: stub_client).call

    assert @query.reload.running? || @query.reload.completed?
  end

  test "creates discovered groups from search results" do
    search_results = {
      "messages" => [
        { "id" => 1, "group_id" => 123, "text" => "wellness tip", "date" => "2026-01-01", "group_members_count" => 50 },
        { "id" => 2, "group_id" => 456, "text" => "AI health", "date" => "2026-01-02", "group_members_count" => 100 },
        { "id" => 3, "group_id" => 123, "text" => "another from same group", "date" => "2026-01-03", "group_members_count" => 50 }
      ]
    }

    stub_client = build_pipeline_client(search_results)

    Growth::ResearchPipeline.new(@query, client: stub_client).call

    assert_equal 2, @query.discovered_groups.count
  end

  test "stores search messages with engagement scores" do
    search_results = {
      "messages" => [
        { "id" => 10, "group_id" => 100, "text" => "test message", "date" => "2026-01-01", "group_members_count" => 200 }
      ]
    }

    stub_client = build_pipeline_client(search_results)

    Growth::ResearchPipeline.new(@query, client: stub_client).call

    group = @query.discovered_groups.find_by(vox_group_id: 100)
    assert_equal 1, group.messages.count
    assert_equal "test message", group.messages.first.content
  end

  test "completes query with results summary" do
    search_results = {
      "messages" => [
        { "id" => 1, "group_id" => 500, "text" => "hello", "date" => "2026-01-01", "group_members_count" => 10 }
      ]
    }

    stub_client = build_pipeline_client(search_results)

    Growth::ResearchPipeline.new(@query, client: stub_client).call

    @query.reload
    assert @query.completed?
    assert_equal 1, @query.results_summary["groups_found"]
    assert_equal 1, @query.results_summary["messages_found"]
  end

  test "marks query as failed on error" do
    stub_client = build_pipeline_client({ "messages" => [] }, search_raises: true)

    assert_raises(RuntimeError) do
      Growth::ResearchPipeline.new(@query, client: stub_client).call
    end

    assert @query.reload.failed?
  end

  private

  def build_pipeline_client(search_results, search_raises: false)
    search_raises_flag = search_raises
    results = search_results

    Struct.new(:results) do
      define_method(:search_raises_flag) { search_raises_flag }

      def search_text(params = {})
        raise RuntimeError, "API error" if search_raises_flag
        results
      end

      def group(group_id)
        { "name" => "Group #{group_id}", "about" => nil, "members_count" => 0, "type" => "public" }
      end

      def group_messages(group_id, params = {})
        { "posts" => [] }
      end

      def ai_analytics(subject, subject_id)
        { "summary" => "ok" }
      end

      def user_report(user_id)
        { "sex" => nil, "language" => nil, "age_range" => nil, "locations" => [],
          "occupation" => nil, "income_range" => nil, "interests" => [],
          "beliefs" => nil, "left_right" => nil, "authoritarian_libertarian" => nil, "is_bot" => false }
      end

      def user_activity_hourly(user_id)
        {}
      end

      def user_activity_weekly(user_id)
        {}
      end

      def user_first_message_date(user_id)
        { "first_message_date" => nil }
      end
    end.new(results)
  end
end
