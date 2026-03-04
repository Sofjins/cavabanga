require "test_helper"

class Growth::MemberProfilerTest < ActiveSupport::TestCase
  setup do
    @profile = MemberProfile.create!(vox_user_id: 42)
  end

  test "stores demographics from user_report response" do
    stub_client = build_stub_client(
      report_data: {
        "sex" => "male",
        "language" => "en",
        "age_range" => "25-34",
        "locations" => [ "US", "UK" ],
        "occupation" => "engineer",
        "income_range" => "50k-100k",
        "interests" => [ "tech", "crypto" ],
        "beliefs" => [ "libertarian" ],
        "is_bot" => false
      }
    )

    Growth::MemberProfiler.new(@profile, client: stub_client).call

    @profile.reload
    assert_equal "male", @profile.demographics["sex"]
    assert_equal "en", @profile.demographics["language"]
    assert_equal "25-34", @profile.demographics["age_range"]
    assert_equal [ "US", "UK" ], @profile.demographics["locations"]
    assert_equal "engineer", @profile.demographics["occupation"]
    assert_equal "50k-100k", @profile.demographics["income_range"]
    assert_equal [ "tech", "crypto" ], @profile.interests
    assert_equal [ "libertarian" ], @profile.beliefs["raw"]
  end

  test "stores activity patterns from hourly and weekly responses" do
    hourly = { "0" => 5, "1" => 3, "12" => 10 }
    weekly = { "mon" => 20, "tue" => 15, "sat" => 8 }

    stub_client = build_stub_client(
      hourly_data: hourly,
      weekly_data: weekly
    )

    Growth::MemberProfiler.new(@profile, client: stub_client).call

    @profile.reload
    assert_equal hourly, @profile.activity_hourly
    assert_equal weekly, @profile.activity_weekly
  end

  test "sets is_bot flag from user_report" do
    stub_client = build_stub_client(
      report_data: {
        "sex" => nil,
        "language" => nil,
        "age_range" => nil,
        "locations" => [],
        "occupation" => nil,
        "income_range" => nil,
        "interests" => [],
        "beliefs" => [],
        "is_bot" => true
      }
    )

    Growth::MemberProfiler.new(@profile, client: stub_client).call

    assert @profile.reload.is_bot
  end

  test "handles api error gracefully without raising" do
    stub_client = build_stub_client(report_raises: true)

    assert_nothing_raised do
      Growth::MemberProfiler.new(@profile, client: stub_client).call
    end
  end

  test "stores first message date when available" do
    stub_client = build_stub_client(
      first_message_data: { "first_message_date" => "2023-06-15" }
    )

    Growth::MemberProfiler.new(@profile, client: stub_client).call

    assert_equal Date.parse("2023-06-15"), @profile.reload.first_message_date
  end

  test "continues when first message date raises api error" do
    stub_client = build_stub_client(first_message_raises: true)

    assert_nothing_raised do
      Growth::MemberProfiler.new(@profile, client: stub_client).call
    end
  end

  private

  def build_stub_client(
    report_data: { "sex" => nil, "language" => nil, "age_range" => nil, "locations" => [], "occupation" => nil, "income_range" => nil, "interests" => [], "beliefs" => [], "is_bot" => false },
    hourly_data: {},
    weekly_data: {},
    first_message_data: { "date" => nil },
    report_raises: false,
    first_message_raises: false
  )
    report_raises_flag = report_raises
    first_message_raises_flag = first_message_raises
    report_response = report_data
    hourly_response = hourly_data
    weekly_response = weekly_data
    first_message_response = first_message_data

    Struct.new(:report_response, :hourly_response, :weekly_response, :first_message_response) do
      define_method(:report_raises_flag) { report_raises_flag }
      define_method(:first_message_raises_flag) { first_message_raises_flag }

      def user_report(user_id)
        raise VoxLab::ApiError.new(500, "server error") if report_raises_flag
        report_response
      end

      def user_activity_hourly(user_id)
        hourly_response
      end

      def user_activity_weekly(user_id)
        weekly_response
      end

      def user_first_message_date(user_id)
        raise VoxLab::ApiError.new(404, "not found") if first_message_raises_flag
        first_message_response
      end
    end.new(report_response, hourly_response, weekly_response, first_message_response)
  end
end
