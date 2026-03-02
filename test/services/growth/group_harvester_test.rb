require "test_helper"

class Growth::GroupHarvesterTest < ActiveSupport::TestCase
  setup do
    @query = ResearchQuery.create!(topic: "crypto communities")
    @group = @query.discovered_groups.create!(vox_group_id: 999)
  end

  test "stores group metadata from api response" do
    stub_client = build_stub_client(
      group_data: { "name" => "Crypto Hub", "description" => "A crypto group", "members_count" => 4200, "type" => "public" }
    )

    Growth::GroupHarvester.new(@group, client: stub_client).call

    @group.reload
    assert_equal "Crypto Hub", @group.name
    assert_equal 4200, @group.member_count
  end

  test "stores messages with calculated engagement scores" do
    stub_client = build_stub_client(
      messages_data: {
        "messages" => [
          { "id" => 101, "text" => "Hello world", "date" => "2026-01-01", "reactions_count" => 10, "replies_count" => 5 },
          { "id" => 102, "text" => "Another post", "date" => "2026-01-02", "reactions_count" => 0, "replies_count" => 0 }
        ]
      }
    )

    Growth::GroupHarvester.new(@group, client: stub_client).call

    assert_equal 2, @group.messages.count

    msg = @group.messages.find_by(vox_message_id: 101)
    assert_equal "Hello world", msg.content
    assert_equal 20.0, msg.engagement_score # (10 * 1.0) + (5 * 2.0)
  end

  test "handles empty messages response gracefully" do
    stub_client = build_stub_client(messages_data: {})

    Growth::GroupHarvester.new(@group, client: stub_client).call

    assert_equal 0, @group.messages.count
  end

  test "handles empty members response gracefully" do
    stub_client = build_stub_client(members_data: {})

    Growth::GroupHarvester.new(@group, client: stub_client).call

    assert_equal 0, @group.member_profiles.count
  end

  test "creates member profiles and links from api response" do
    stub_client = build_stub_client(
      members_data: {
        "members" => [
          { "user_id" => 11 },
          { "user_id" => 22 }
        ]
      }
    )

    Growth::GroupHarvester.new(@group, client: stub_client).call

    assert_equal 2, @group.member_profiles.count
    assert MemberProfile.exists?(vox_user_id: 11)
    assert MemberProfile.exists?(vox_user_id: 22)
  end

  test "skips member entries without user_id" do
    stub_client = build_stub_client(
      members_data: {
        "members" => [
          { "user_id" => nil },
          { "user_id" => 33 }
        ]
      }
    )

    Growth::GroupHarvester.new(@group, client: stub_client).call

    assert_equal 1, @group.member_profiles.count
  end

  test "merges ai analytics into group metadata" do
    stub_client = build_stub_client(
      group_data: { "name" => "Test", "description" => nil, "members_count" => 100, "type" => "public" },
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

  private

  def build_stub_client(
    group_data: { "name" => "Default", "description" => nil, "members_count" => 0, "type" => "public" },
    messages_data: { "messages" => [] },
    members_data: { "members" => [] },
    reactions_data: { "reactions" => [] },
    ai_data: { "summary" => "ok" },
    ai_raises: false
  )
    ai_raises_flag = ai_raises
    ai_response = ai_data

    Struct.new(:group_data, :messages_data, :members_data, :reactions_data) do
      define_method(:ai_raises_flag) { ai_raises_flag }
      define_method(:ai_response) { ai_response }

      def group(group_id)
        group_data
      end

      def group_messages(group_id)
        messages_data
      end

      def group_members(group_id)
        members_data
      end

      def post_reactions(group_id, msg_id)
        reactions_data
      end

      def ai_analytics(subject, subject_id)
        raise VoxLab::ApiError.new(404, "not found") if ai_raises_flag
        ai_response
      end
    end.new(group_data, messages_data, members_data, reactions_data)
  end
end
