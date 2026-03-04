require "test_helper"

class Growth::GroupHarvesterTest < ActiveSupport::TestCase
  setup do
    @query = ResearchQuery.create!(topic: "crypto communities")
    @group = @query.discovered_groups.create!(vox_group_id: 999)
  end

  test "stores group metadata from api response" do
    stub_client = build_stub_client(
      group_data: { "name" => "Crypto Hub", "about" => "A crypto group", "members_count" => 4200, "type" => "public" }
    )

    Growth::GroupHarvester.new(@group, client: stub_client).call

    @group.reload
    assert_equal "Crypto Hub", @group.name
    assert_equal "A crypto group", @group.description
    assert_equal 4200, @group.member_count
  end

  test "stores messages with calculated engagement scores" do
    @group.update!(member_count: 100)
    stub_client = build_stub_client(
      messages_data: { "posts" => [ "Hello world", "Another post with **bold** formatting" ] }
    )

    Growth::GroupHarvester.new(@group, client: stub_client).call

    assert_equal 2, @group.messages.count

    msg = @group.messages.find_by(vox_message_id: "999_post_0")
    assert_equal "Hello world", msg.content
    assert msg.engagement_score > 0.0
  end

  test "handles empty messages response gracefully" do
    stub_client = build_stub_client(messages_data: {})

    Growth::GroupHarvester.new(@group, client: stub_client).call

    assert_equal 0, @group.messages.count
  end

  test "skips non-string posts" do
    stub_client = build_stub_client(
      messages_data: { "posts" => [ nil, "", "Valid post" ] }
    )

    Growth::GroupHarvester.new(@group, client: stub_client).call

    assert_equal 1, @group.messages.count
  end

  test "merges ai analytics into group metadata" do
    stub_client = build_stub_client(
      group_data: { "name" => "Test", "about" => nil, "members_count" => 100, "type" => "public" },
      ai_data: { "sentiment" => "positive", "topics" => [ "crypto" ] }
    )

    Growth::GroupHarvester.new(@group, client: stub_client).call

    @group.reload
    assert_equal "positive", @group.metadata.dig("ai_analytics", "sentiment")
  end

  test "continues when ai analytics raises api error" do
    stub_client = build_stub_client(ai_raises: true)

    assert_nothing_raised do
      Growth::GroupHarvester.new(@group, client: stub_client).call
    end
  end

  test "continues when group_messages raises api error" do
    stub_client = build_stub_client(messages_raises: true)

    assert_nothing_raised do
      Growth::GroupHarvester.new(@group, client: stub_client).call
    end
  end

  private

  def build_stub_client(
    group_data: { "name" => "Default", "about" => nil, "members_count" => 0, "type" => "public" },
    messages_data: { "posts" => [] },
    ai_data: { "summary" => "ok" },
    ai_raises: false,
    messages_raises: false
  )
    ai_raises_flag = ai_raises
    messages_raises_flag = messages_raises
    ai_response = ai_data

    Struct.new(:group_data, :messages_data) do
      define_method(:ai_raises_flag) { ai_raises_flag }
      define_method(:messages_raises_flag) { messages_raises_flag }
      define_method(:ai_response) { ai_response }

      def group(group_id)
        group_data
      end

      def group_messages(group_id, params = {})
        raise VoxLab::ApiError.new(404, "not found") if messages_raises_flag
        messages_data
      end

      def ai_analytics(subject, subject_id)
        raise VoxLab::ApiError.new(404, "not found") if ai_raises_flag
        ai_response
      end
    end.new(group_data, messages_data)
  end
end
