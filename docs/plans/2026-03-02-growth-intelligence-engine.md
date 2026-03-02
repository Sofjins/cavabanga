# Growth Intelligence Engine — Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a Rails backend + dashboard that reverse-engineers Telegram channel growth patterns via VOX-LAB API, stores data in PostgreSQL, and surfaces actionable growth intelligence.

**Architecture:** Research pipeline orchestrator triggers VOX-LAB API calls via background jobs (Solid Queue), stores normalized data in Postgres, and serves a dark-themed dashboard for browsing results. Existing API-only layer stays untouched — dashboard adds a parallel controller namespace.

**Tech Stack:** Rails 8.1, PostgreSQL, Solid Queue, Turbo/Stimulus, Faraday (existing VOX-LAB client)

---

## Task 1: Enable Views & Test Infrastructure

**Files:**
- Modify: `config/application.rb`
- Modify: `Gemfile`
- Create: `app/views/layouts/application.html.erb`
- Create: `test/test_helper.rb`
- Create: `test/models/.keep`
- Create: `test/services/.keep`
- Create: `test/jobs/.keep`
- Create: `test/controllers/.keep`

**Context:** App is currently `api_only = true` with zero test infrastructure. We need views for the dashboard and minitest for TDD.

**Step 1: Flip api_only and add asset gems**

In `config/application.rb`, change `config.api_only = true` to `config.api_only = false`.

In `Gemfile`, add:
```ruby
gem "propshaft"
gem "turbo-rails"
gem "stimulus-rails"
```

**Step 2: Bundle and install**

```bash
bundle install
bin/rails turbo:install
bin/rails stimulus:install
```

**Step 3: Create application layout**

Create `app/views/layouts/application.html.erb` with dark theme matching the existing `api-overview.html` aesthetic (monospace font, dark background `#0a0a0f`, cyan/purple accents).

**Step 4: Create test helper**

Create `test/test_helper.rb`:
```ruby
ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    parallelize(workers: :number_of_processors)
    fixtures :all
  end
end
```

**Step 5: Run to verify**

```bash
bin/rails test
bin/rails server
# Visit http://localhost:3000 — should render without error
```

**Step 6: Commit**

```bash
git add -A
git commit -m "feat: enable views, add Turbo/Stimulus, set up test infrastructure"
```

---

## Task 2: Database Migrations

**Files:**
- Create: `db/migrate/TIMESTAMP_create_research_queries.rb`
- Create: `db/migrate/TIMESTAMP_create_discovered_groups.rb`
- Create: `db/migrate/TIMESTAMP_create_messages.rb`
- Create: `db/migrate/TIMESTAMP_create_reactions.rb`
- Create: `db/migrate/TIMESTAMP_create_member_profiles.rb`
- Create: `db/migrate/TIMESTAMP_create_group_member_links.rb`
- Create: `db/migrate/TIMESTAMP_create_analysis_reports.rb`

**Context:** No existing migrations for business data. The schema matches the approved design doc.

**Step 1: Generate migrations**

```bash
bin/rails generate migration CreateResearchQueries topic:text status:integer query_params:jsonb results_summary:jsonb completed_at:datetime
bin/rails generate migration CreateDiscoveredGroups research_query:references vox_group_id:bigint name:string description:text member_count:integer group_type:string metadata:jsonb growth_score:float engagement_score:float
bin/rails generate migration CreateMessages discovered_group:references vox_message_id:bigint content:text posted_at:datetime reaction_count:integer reply_count:integer engagement_score:float metadata:jsonb
bin/rails generate migration CreateReactions message:references emoji:string count:integer time_series:jsonb first_reaction_at:datetime peak_reaction_at:datetime
bin/rails generate migration CreateMemberProfiles vox_user_id:bigint demographics:jsonb interests:jsonb beliefs:jsonb is_bot:boolean activity_hourly:jsonb activity_weekly:jsonb first_message_date:datetime registration_date:datetime
bin/rails generate migration CreateGroupMemberLinks discovered_group:references member_profile:references first_seen_at:datetime engagement_level:string
bin/rails generate migration CreateAnalysisReports research_query:references report_type:string content:text data:jsonb
```

**Step 2: Edit migrations to add indexes and defaults**

In `CreateResearchQueries`, add:
```ruby
t.integer :status, default: 0, null: false  # 0=pending, 1=running, 2=completed, 3=failed
```

In `CreateDiscoveredGroups`, add:
```ruby
add_index :discovered_groups, :vox_group_id
```

In `CreateMessages`, add:
```ruby
add_index :messages, :vox_message_id
add_index :messages, :engagement_score
```

In `CreateMemberProfiles`, add:
```ruby
add_index :member_profiles, :vox_user_id, unique: true
```

In `CreateGroupMemberLinks`, add:
```ruby
add_index :group_member_links, [:discovered_group_id, :member_profile_id], unique: true, name: "idx_group_member_unique"
```

**Step 3: Run migrations**

```bash
bin/rails db:migrate
```

**Step 4: Verify schema**

```bash
bin/rails db:schema:dump
# Check db/schema.rb has all tables with correct columns and indexes
```

**Step 5: Commit**

```bash
git add -A
git commit -m "feat: add database schema for growth intelligence engine"
```

---

## Task 3: Models

**Files:**
- Create: `app/models/research_query.rb`
- Create: `app/models/discovered_group.rb`
- Create: `app/models/message.rb`
- Create: `app/models/reaction.rb`
- Create: `app/models/member_profile.rb`
- Create: `app/models/group_member_link.rb`
- Create: `app/models/analysis_report.rb`
- Create: `test/models/research_query_test.rb`
- Create: `test/models/discovered_group_test.rb`

**Step 1: Write model tests**

`test/models/research_query_test.rb`:
```ruby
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
```

**Step 2: Run tests to verify they fail**

```bash
bin/rails test test/models/research_query_test.rb
# Expected: FAIL — ResearchQuery not defined
```

**Step 3: Implement all models**

`app/models/research_query.rb`:
```ruby
class ResearchQuery < ApplicationRecord
  has_many :discovered_groups, dependent: :destroy
  has_many :analysis_reports, dependent: :destroy

  enum :status, { pending: 0, running: 1, completed: 2, failed: 3 }

  validates :topic, presence: true

  scope :recent, -> { order(created_at: :desc) }
end
```

`app/models/discovered_group.rb`:
```ruby
class DiscoveredGroup < ApplicationRecord
  belongs_to :research_query
  has_many :messages, dependent: :destroy
  has_many :group_member_links, dependent: :destroy
  has_many :member_profiles, through: :group_member_links

  validates :vox_group_id, presence: true

  scope :by_engagement, -> { order(engagement_score: :desc) }
  scope :by_growth, -> { order(growth_score: :desc) }
end
```

`app/models/message.rb`:
```ruby
class Message < ApplicationRecord
  belongs_to :discovered_group
  has_many :reactions, dependent: :destroy

  validates :vox_message_id, presence: true

  scope :by_engagement, -> { order(engagement_score: :desc) }
  scope :recent, -> { order(posted_at: :desc) }
end
```

`app/models/reaction.rb`:
```ruby
class Reaction < ApplicationRecord
  belongs_to :message

  validates :emoji, presence: true
end
```

`app/models/member_profile.rb`:
```ruby
class MemberProfile < ApplicationRecord
  has_many :group_member_links, dependent: :destroy
  has_many :discovered_groups, through: :group_member_links

  validates :vox_user_id, presence: true, uniqueness: true

  scope :humans, -> { where(is_bot: false) }
  scope :bots, -> { where(is_bot: true) }
end
```

`app/models/group_member_link.rb`:
```ruby
class GroupMemberLink < ApplicationRecord
  belongs_to :discovered_group
  belongs_to :member_profile
end
```

`app/models/analysis_report.rb`:
```ruby
class AnalysisReport < ApplicationRecord
  belongs_to :research_query

  validates :report_type, presence: true

  scope :by_type, ->(type) { where(report_type: type) }
end
```

**Step 4: Run tests**

```bash
bin/rails test test/models/
# Expected: all pass
```

**Step 5: Commit**

```bash
git add -A
git commit -m "feat: add models with associations and validations"
```

---

## Task 4: Research Pipeline Service

**Files:**
- Create: `app/services/growth/research_pipeline.rb`
- Create: `test/services/growth/research_pipeline_test.rb`

**Context:** This is the orchestrator. Given a topic, it calls `search_text`, extracts group IDs, and enqueues harvest jobs for each group.

**Step 1: Write failing test**

`test/services/growth/research_pipeline_test.rb`:
```ruby
require "test_helper"

class Growth::ResearchPipelineTest < ActiveSupport::TestCase
  setup do
    @query = ResearchQuery.create!(topic: "AI wellness")
  end

  test "sets query to running" do
    mock_client = Minitest::Mock.new
    mock_client.expect :search_text, { "results" => [] }, [{ q: "AI wellness" }]

    Growth::ResearchPipeline.new(@query, client: mock_client).call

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

    mock_client = Minitest::Mock.new
    mock_client.expect :search_text, search_results, [{ q: "AI wellness" }]

    Growth::ResearchPipeline.new(@query, client: mock_client).call

    # Should deduplicate: 123 and 456 only
    assert_equal 2, @query.discovered_groups.count
  end
end
```

**Step 2: Run test to verify failure**

```bash
bin/rails test test/services/growth/research_pipeline_test.rb
# Expected: FAIL — Growth::ResearchPipeline not defined
```

**Step 3: Implement**

`app/services/growth/research_pipeline.rb`:
```ruby
module Growth
  class ResearchPipeline
    def initialize(query, client: VoxLab::Client.new)
      @query = query
      @client = client
    end

    def call
      @query.running!

      results = @client.search_text(q: @query.topic)
      group_ids = extract_group_ids(results)

      group_ids.each do |group_id|
        @query.discovered_groups.find_or_create_by!(vox_group_id: group_id)
      end

      enqueue_harvest_jobs

      @query.update!(results_summary: { groups_found: group_ids.size })
    rescue => e
      @query.update!(status: :failed, results_summary: { error: e.message })
      raise
    end

    private

    def extract_group_ids(results)
      Array(results["results"])
        .filter_map { |r| r["group_id"] }
        .uniq
    end

    def enqueue_harvest_jobs
      @query.discovered_groups.each do |group|
        GroupHarvestJob.perform_later(group.id)
      end
    end
  end
end
```

**Step 4: Run tests**

```bash
bin/rails test test/services/growth/research_pipeline_test.rb
# Expected: PASS
```

**Step 5: Commit**

```bash
git add -A
git commit -m "feat: add research pipeline service for topic discovery"
```

---

## Task 5: Group Harvester Service

**Files:**
- Create: `app/services/growth/group_harvester.rb`
- Create: `test/services/growth/group_harvester_test.rb`

**Context:** Takes a DiscoveredGroup, calls VOX-LAB to fetch group metadata, messages, members, and AI analytics. Stores everything.

**Step 1: Write failing test**

`test/services/growth/group_harvester_test.rb`:
```ruby
require "test_helper"

class Growth::GroupHarvesterTest < ActiveSupport::TestCase
  setup do
    query = ResearchQuery.create!(topic: "test")
    @group = query.discovered_groups.create!(vox_group_id: 12345)
  end

  test "stores group metadata" do
    client = mock_vox_client(
      group: { "name" => "AI News", "description" => "Daily AI", "members_count" => 5000, "type" => "channel" },
      messages: { "messages" => [] },
      members: { "members" => [] },
      ai: { "report" => "interesting" }
    )

    Growth::GroupHarvester.new(@group, client: client).call

    @group.reload
    assert_equal "AI News", @group.name
    assert_equal 5000, @group.member_count
  end

  test "stores messages with engagement scores" do
    client = mock_vox_client(
      group: { "name" => "Test", "members_count" => 100, "type" => "group" },
      messages: { "messages" => [
        { "id" => 1, "text" => "Hello world", "date" => "2026-01-01T12:00:00Z", "reactions_count" => 50, "replies_count" => 10 },
        { "id" => 2, "text" => "Boring post", "date" => "2026-01-02T12:00:00Z", "reactions_count" => 2, "replies_count" => 0 }
      ]},
      members: { "members" => [] },
      ai: {}
    )

    Growth::GroupHarvester.new(@group, client: client).call

    assert_equal 2, @group.messages.count
    top = @group.messages.by_engagement.first
    assert_equal "Hello world", top.content
  end

  private

  def mock_vox_client(group:, messages:, members:, ai:)
    client = Minitest::Mock.new
    client.expect :group, group, [12345]
    client.expect :group_messages, messages, [12345]
    client.expect :group_members, members, [12345]
    client.expect :ai_analytics, ai, ["group", 12345]
    client
  end
end
```

**Step 2: Run test to verify failure**

```bash
bin/rails test test/services/growth/group_harvester_test.rb
```

**Step 3: Implement**

`app/services/growth/group_harvester.rb`:
```ruby
module Growth
  class GroupHarvester
    MEMBER_SAMPLE_SIZE = 50

    def initialize(group, client: VoxLab::Client.new)
      @group = group
      @client = client
    end

    def call
      harvest_metadata
      harvest_messages
      harvest_members
      harvest_ai_analytics
    end

    private

    def harvest_metadata
      data = @client.group(@group.vox_group_id)
      @group.update!(
        name: data["name"],
        description: data["description"],
        member_count: data["members_count"],
        group_type: data["type"],
        metadata: data
      )
    end

    def harvest_messages
      data = @client.group_messages(@group.vox_group_id)
      Array(data["messages"]).each do |msg|
        @group.messages.find_or_initialize_by(vox_message_id: msg["id"]).tap do |m|
          m.content = msg["text"]
          m.posted_at = msg["date"]
          m.reaction_count = msg["reactions_count"].to_i
          m.reply_count = msg["replies_count"].to_i
          m.engagement_score = calculate_engagement(msg)
          m.metadata = msg
          m.save!
        end
      end

      harvest_reactions_for_top_messages
    end

    def harvest_reactions_for_top_messages
      @group.messages.by_engagement.limit(10).each do |message|
        data = @client.post_reactions(@group.vox_group_id, message.vox_message_id)
        store_reactions(message, data)
      rescue VoxLab::ApiError
        next
      end
    end

    def store_reactions(message, data)
      return unless data.is_a?(Hash)

      Array(data["reactions"]).each do |reaction|
        message.reactions.find_or_initialize_by(emoji: reaction["emoji"]).tap do |r|
          r.count = reaction["count"].to_i
          r.time_series = reaction["time_series"]
          r.save!
        end
      end
    end

    def harvest_members
      data = @client.group_members(@group.vox_group_id)
      members = Array(data["members"]).first(MEMBER_SAMPLE_SIZE)

      members.each do |member_data|
        user_id = member_data["user_id"]
        next unless user_id

        profile = MemberProfile.find_or_create_by!(vox_user_id: user_id)
        @group.group_member_links.find_or_create_by!(member_profile: profile)

        MemberProfileJob.perform_later(profile.id) if profile.demographics.blank?
      end
    end

    def harvest_ai_analytics
      data = @client.ai_analytics("group", @group.vox_group_id)
      @group.update!(metadata: (@group.metadata || {}).merge("ai_analytics" => data))
    rescue VoxLab::ApiError
      # AI analytics may not be available for all groups
    end

    def calculate_engagement(msg)
      reactions = msg["reactions_count"].to_i
      replies = msg["replies_count"].to_i
      (reactions * 1.0) + (replies * 2.0)
    end
  end
end
```

**Step 4: Run tests**

```bash
bin/rails test test/services/growth/group_harvester_test.rb
```

**Step 5: Commit**

```bash
git add -A
git commit -m "feat: add group harvester service for channel data collection"
```

---

## Task 6: Member Profiler Service

**Files:**
- Create: `app/services/growth/member_profiler.rb`
- Create: `test/services/growth/member_profiler_test.rb`

**Context:** Fetches full profile data for a MemberProfile from VOX-LAB: demographics, interests, beliefs, activity patterns.

**Step 1: Write failing test**

`test/services/growth/member_profiler_test.rb`:
```ruby
require "test_helper"

class Growth::MemberProfilerTest < ActiveSupport::TestCase
  setup do
    @profile = MemberProfile.create!(vox_user_id: 99999)
  end

  test "stores demographics from user_report" do
    client = Minitest::Mock.new
    client.expect :user_report, {
      "sex" => "male", "language" => "en", "age_range" => "25-34",
      "locations" => [{ "country" => "US" }],
      "interests" => [{ "name" => "AI", "probability" => 0.9 }],
      "beliefs" => { "left_right" => 0.3, "auth_lib" => -0.2 },
      "is_bot" => false
    }, [99999]
    client.expect :user_activity_hourly, { "hours" => (0..23).map { |h| { "hour" => h, "count" => rand(100) } } }, [99999]
    client.expect :user_activity_weekly, { "days" => %w[Mon Tue Wed Thu Fri Sat Sun].map { |d| { "day" => d, "count" => rand(500) } } }, [99999]
    client.expect :user_first_message_date, { "date" => "2024-06-15T10:00:00Z" }, [99999]

    Growth::MemberProfiler.new(@profile, client: client).call

    @profile.reload
    assert_equal false, @profile.is_bot
    assert_includes @profile.interests.to_json, "AI"
    assert @profile.activity_hourly.present?
  end
end
```

**Step 2: Run test to verify failure**

```bash
bin/rails test test/services/growth/member_profiler_test.rb
```

**Step 3: Implement**

`app/services/growth/member_profiler.rb`:
```ruby
module Growth
  class MemberProfiler
    def initialize(profile, client: VoxLab::Client.new)
      @profile = profile
      @client = client
    end

    def call
      fetch_report
      fetch_activity
      fetch_first_message
    rescue VoxLab::ApiError => e
      Rails.logger.warn "MemberProfiler failed for #{@profile.vox_user_id}: #{e.message}"
    end

    private

    def fetch_report
      data = @client.user_report(@profile.vox_user_id)
      @profile.update!(
        demographics: {
          sex: data["sex"],
          language: data["language"],
          age_range: data["age_range"],
          locations: data["locations"],
          occupation: data["occupation"],
          income_range: data["income_range"]
        },
        interests: data["interests"],
        beliefs: data["beliefs"],
        is_bot: data["is_bot"] || false
      )
    end

    def fetch_activity
      hourly = @client.user_activity_hourly(@profile.vox_user_id)
      weekly = @client.user_activity_weekly(@profile.vox_user_id)
      @profile.update!(
        activity_hourly: hourly,
        activity_weekly: weekly
      )
    end

    def fetch_first_message
      data = @client.user_first_message_date(@profile.vox_user_id)
      @profile.update!(first_message_date: data["date"])
    rescue VoxLab::ApiError
      # Not all users have first message date
    end
  end
end
```

**Step 4: Run tests**

```bash
bin/rails test test/services/growth/member_profiler_test.rb
```

**Step 5: Commit**

```bash
git add -A
git commit -m "feat: add member profiler service for user demographics"
```

---

## Task 7: Background Jobs

**Files:**
- Create: `app/jobs/research_pipeline_job.rb`
- Create: `app/jobs/group_harvest_job.rb`
- Create: `app/jobs/member_profile_job.rb`
- Create: `app/jobs/research_completion_job.rb`
- Create: `test/jobs/research_pipeline_job_test.rb`

**Context:** Pipeline orchestration via Solid Queue. Jobs run async with retry logic.

**Step 1: Write failing test**

`test/jobs/research_pipeline_job_test.rb`:
```ruby
require "test_helper"

class ResearchPipelineJobTest < ActiveSupport::TestCase
  test "enqueues without error" do
    query = ResearchQuery.create!(topic: "test")
    assert_nothing_raised do
      ResearchPipelineJob.perform_later(query.id)
    end
  end
end
```

**Step 2: Run test to verify failure**

```bash
bin/rails test test/jobs/research_pipeline_job_test.rb
```

**Step 3: Implement all jobs**

`app/jobs/research_pipeline_job.rb`:
```ruby
class ResearchPipelineJob < ApplicationJob
  queue_as :default
  retry_on VoxLab::ApiError, wait: :polynomially_longer, attempts: 3

  def perform(research_query_id)
    query = ResearchQuery.find(research_query_id)
    Growth::ResearchPipeline.new(query).call
  end
end
```

`app/jobs/group_harvest_job.rb`:
```ruby
class GroupHarvestJob < ApplicationJob
  queue_as :default
  retry_on VoxLab::ApiError, wait: :polynomially_longer, attempts: 3

  def perform(discovered_group_id)
    group = DiscoveredGroup.find(discovered_group_id)
    Growth::GroupHarvester.new(group).call

    check_research_completion(group.research_query)
  end

  private

  def check_research_completion(query)
    return unless all_groups_harvested?(query)

    ResearchCompletionJob.perform_later(query.id)
  end

  def all_groups_harvested?(query)
    query.discovered_groups.where(name: nil).none?
  end
end
```

`app/jobs/member_profile_job.rb`:
```ruby
class MemberProfileJob < ApplicationJob
  queue_as :low_priority
  retry_on VoxLab::ApiError, wait: :polynomially_longer, attempts: 3

  def perform(member_profile_id)
    profile = MemberProfile.find(member_profile_id)
    Growth::MemberProfiler.new(profile).call
  end
end
```

`app/jobs/research_completion_job.rb`:
```ruby
class ResearchCompletionJob < ApplicationJob
  queue_as :default

  def perform(research_query_id)
    query = ResearchQuery.find(research_query_id)

    summary = build_summary(query)
    query.update!(status: :completed, results_summary: summary, completed_at: Time.current)
  end

  private

  def build_summary(query)
    groups = query.discovered_groups
    messages = Message.where(discovered_group: groups)
    profiles = MemberProfile.joins(:group_member_links)
                            .where(group_member_links: { discovered_group: groups })

    {
      groups_analyzed: groups.count,
      total_messages: messages.count,
      total_members_profiled: profiles.count,
      top_group: groups.by_engagement.first&.name,
      avg_engagement: messages.average(:engagement_score)&.round(2),
      bot_percentage: profiles.any? ? (profiles.bots.count.to_f / profiles.count * 100).round(1) : 0
    }
  end
end
```

**Step 4: Run tests**

```bash
bin/rails test test/jobs/
```

**Step 5: Commit**

```bash
git add -A
git commit -m "feat: add background jobs for research pipeline"
```

---

## Task 8: Dashboard Layout & Styling

**Files:**
- Modify: `app/views/layouts/application.html.erb`
- Create: `app/assets/stylesheets/application.css`
- Create: `app/views/shared/_nav.html.erb`
- Modify: `config/routes.rb`

**Context:** Dark cyberpunk theme matching `api-overview.html`. Monospace font, neon accents. No CSS framework — hand-rolled to match existing aesthetic.

**Step 1: Create the stylesheet**

`app/assets/stylesheets/application.css` — dark theme with:
- Background: `#0a0a0f`, surfaces: `#12121a` / `#1a1a2e`
- Text: `#e0e0e8`, dim: `#8888a0`
- Accent: `#00d4ff` (cyan), `#7c3aed` (purple)
- Status colors: green `#22c55e`, orange `#f59e0b`, red `#ef4444`
- Font: `'SF Mono', 'Fira Code', 'JetBrains Mono', monospace`
- Card, table, form, button, badge, grid, and progress bar component styles

**Step 2: Create layout**

`app/views/layouts/application.html.erb`:
```erb
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Cavabanga GrowthOS</title>
  <%= stylesheet_link_tag "application" %>
  <%= javascript_importmap_tags %>
</head>
<body>
  <%= render "shared/nav" %>
  <main class="container">
    <% if flash[:notice] %><div class="flash notice"><%= flash[:notice] %></div><% end %>
    <% if flash[:alert] %><div class="flash alert"><%= flash[:alert] %></div><% end %>
    <%= yield %>
  </main>
</body>
</html>
```

**Step 3: Create navigation partial**

`app/views/shared/_nav.html.erb` — top nav bar with links to: Research, Channels, Analysis, Reports.

**Step 4: Verify in browser**

```bash
bin/rails server
# Visit http://localhost:3000 — should render dark themed layout
```

**Step 5: Commit**

```bash
git add -A
git commit -m "feat: add dark cyberpunk dashboard layout and styling"
```

---

## Task 9: Research Queries Controller & Views

**Files:**
- Create: `app/controllers/dashboard/research_queries_controller.rb`
- Create: `app/views/dashboard/research_queries/index.html.erb`
- Create: `app/views/dashboard/research_queries/show.html.erb`
- Create: `app/views/dashboard/research_queries/new.html.erb`
- Modify: `config/routes.rb`
- Create: `test/controllers/dashboard/research_queries_controller_test.rb`

**Context:** The main entry point. User enters a topic, kicks off the pipeline, sees results.

**Step 1: Write controller test**

`test/controllers/dashboard/research_queries_controller_test.rb`:
```ruby
require "test_helper"

class Dashboard::ResearchQueriesControllerTest < ActionDispatch::IntegrationTest
  test "index renders" do
    get dashboard_research_queries_path
    assert_response :success
  end

  test "create enqueues pipeline job" do
    assert_difference "ResearchQuery.count", 1 do
      post dashboard_research_queries_path, params: { research_query: { topic: "AI wellness" } }
    end
    assert_redirected_to dashboard_research_query_path(ResearchQuery.last)
  end

  test "show renders query details" do
    query = ResearchQuery.create!(topic: "test topic")
    get dashboard_research_query_path(query)
    assert_response :success
  end
end
```

**Step 2: Run tests to verify failure**

```bash
bin/rails test test/controllers/dashboard/
```

**Step 3: Add routes**

In `config/routes.rb`, add above the `namespace :api` block:
```ruby
namespace :dashboard do
  resources :research_queries, only: [:index, :new, :create, :show]
  resources :groups, only: [:show]
  resource :analysis, only: [:show]
  resources :reports, only: [:index, :show]
end

root "dashboard/research_queries#index"
```

**Step 4: Implement controller**

`app/controllers/dashboard/research_queries_controller.rb`:
```ruby
module Dashboard
  class ResearchQueriesController < ApplicationController
    def index
      @queries = ResearchQuery.recent.limit(20)
    end

    def new
      @query = ResearchQuery.new
    end

    def create
      @query = ResearchQuery.new(query_params)

      if @query.save
        ResearchPipelineJob.perform_later(@query.id)
        redirect_to dashboard_research_query_path(@query), notice: "Research started"
      else
        render :new, status: :unprocessable_entity
      end
    end

    def show
      @query = ResearchQuery.find(params[:id])
      @groups = @query.discovered_groups.by_engagement
    end

    private

    def query_params
      params.require(:research_query).permit(:topic)
    end
  end
end
```

**Note:** This controller inherits from `ApplicationController` which now inherits from `ActionController::Base` (since we flipped `api_only`). The existing API controllers under `Api::V1::BaseController` inherit from `ActionController::API` explicitly — verify this or update `Api::V1::BaseController` to explicitly inherit from `ActionController::API` to keep the API layer unchanged.

**Step 5: Implement views**

`index.html.erb` — query input form + table of recent research queries with status badges
`new.html.erb` — simple form with topic input field
`show.html.erb` — query details, pipeline status, list of discovered groups with engagement scores, member counts

**Step 6: Run tests**

```bash
bin/rails test test/controllers/dashboard/
```

**Step 7: Commit**

```bash
git add -A
git commit -m "feat: add research queries dashboard with CRUD"
```

---

## Task 10: Channel Detail View

**Files:**
- Create: `app/controllers/dashboard/groups_controller.rb`
- Create: `app/views/dashboard/groups/show.html.erb`
- Create: `test/controllers/dashboard/groups_controller_test.rb`

**Context:** Deep dive into a discovered channel: top messages, reaction breakdown, member demographics, growth indicators.

**Step 1: Write controller test**

```ruby
require "test_helper"

class Dashboard::GroupsControllerTest < ActionDispatch::IntegrationTest
  test "show renders group details" do
    query = ResearchQuery.create!(topic: "test")
    group = query.discovered_groups.create!(vox_group_id: 123, name: "Test Group", member_count: 500)
    get dashboard_group_path(group)
    assert_response :success
  end
end
```

**Step 2: Implement controller**

`app/controllers/dashboard/groups_controller.rb`:
```ruby
module Dashboard
  class GroupsController < ApplicationController
    def show
      @group = DiscoveredGroup.find(params[:id])
      @messages = @group.messages.by_engagement.limit(50)
      @members = @group.member_profiles.humans.limit(20)
      @top_reactions = Reaction.joins(:message)
                               .where(messages: { discovered_group: @group })
                               .group(:emoji)
                               .sum(:count)
                               .sort_by { |_, v| -v }
                               .first(10)
    end
  end
end
```

**Step 3: Implement view**

`show.html.erb` displays:
- Group header: name, member count, type, engagement score
- Top messages table: content (truncated), reactions, replies, engagement score, posted date
- Reaction emoji breakdown: bar chart of top 10 emojis
- Member demographics summary: aggregated interests, languages, locations from member_profiles
- AI analytics excerpt from group metadata

**Step 4: Run tests and verify**

```bash
bin/rails test test/controllers/dashboard/groups_controller_test.rb
```

**Step 5: Commit**

```bash
git add -A
git commit -m "feat: add channel detail view with engagement metrics"
```

---

## Task 11: Analysis Views

**Files:**
- Create: `app/controllers/dashboard/analyses_controller.rb`
- Create: `app/views/dashboard/analyses/show.html.erb`
- Create: `app/services/growth/content_analyzer.rb`
- Create: `app/services/growth/timing_analyzer.rb`
- Create: `app/services/growth/audience_analyzer.rb`
- Create: `test/services/growth/content_analyzer_test.rb`
- Create: `test/services/growth/timing_analyzer_test.rb`

**Context:** Cross-query analysis views. Content patterns, timing grid, audience composite profile. These services query the local Postgres data — no API calls.

**Step 1: Write content analyzer test**

`test/services/growth/content_analyzer_test.rb`:
```ruby
require "test_helper"

class Growth::ContentAnalyzerTest < ActiveSupport::TestCase
  test "returns top words from high-engagement messages" do
    query = ResearchQuery.create!(topic: "test")
    group = query.discovered_groups.create!(vox_group_id: 1)
    group.messages.create!(vox_message_id: 1, content: "AI is changing everything about wellness", engagement_score: 100, posted_at: Time.current)
    group.messages.create!(vox_message_id: 2, content: "AI wellness apps are the future of health", engagement_score: 80, posted_at: Time.current)
    group.messages.create!(vox_message_id: 3, content: "boring post nobody cares about", engagement_score: 1, posted_at: Time.current)

    result = Growth::ContentAnalyzer.new(query).call

    assert result[:top_words].any?
    assert result[:high_engagement_messages].length <= 20
  end
end
```

**Step 2: Implement analyzers**

`app/services/growth/content_analyzer.rb`:
```ruby
module Growth
  class ContentAnalyzer
    STOP_WORDS = %w[the a an is are was were be been being have has had do does did will would shall should may might can could and or but if then else when at by for with about against between through during before after above below to from up down in out on off over under].to_set

    def initialize(query)
      @query = query
    end

    def call
      messages = Message.where(discovered_group: @query.discovered_groups)

      {
        high_engagement_messages: top_messages(messages),
        top_words: word_frequency(messages.where("engagement_score > ?", median_engagement(messages))),
        engagement_distribution: engagement_buckets(messages),
        avg_message_length: messages.where.not(content: nil).average("length(content)")&.round(0),
        total_messages: messages.count
      }
    end

    private

    def top_messages(messages)
      messages.by_engagement.limit(20).map do |m|
        { content: m.content, score: m.engagement_score, reactions: m.reaction_count, posted_at: m.posted_at }
      end
    end

    def word_frequency(messages)
      words = messages.pluck(:content).compact.flat_map { |c| c.downcase.scan(/[a-z]{3,}/) }
      words.reject { |w| STOP_WORDS.include?(w) }
           .tally
           .sort_by { |_, count| -count }
           .first(50)
           .to_h
    end

    def median_engagement(messages)
      scores = messages.pluck(:engagement_score).compact.sort
      return 0 if scores.empty?
      scores[scores.length / 2] || 0
    end

    def engagement_buckets(messages)
      messages.group("FLOOR(engagement_score / 10) * 10").count
    end
  end
end
```

`app/services/growth/timing_analyzer.rb`:
```ruby
module Growth
  class TimingAnalyzer
    def initialize(query)
      @query = query
    end

    def call
      messages = Message.where(discovered_group: @query.discovered_groups).where.not(posted_at: nil)
      profiles = MemberProfile.joins(:group_member_links)
                              .where(group_member_links: { discovered_group: @query.discovered_groups })

      {
        posting_by_hour: messages.group("EXTRACT(HOUR FROM posted_at)::int").count.sort.to_h,
        posting_by_day: messages.group("EXTRACT(DOW FROM posted_at)::int").count.sort.to_h,
        engagement_by_hour: engagement_by_hour(messages),
        audience_active_hours: aggregate_hourly_activity(profiles),
        best_posting_windows: best_windows(messages)
      }
    end

    private

    def engagement_by_hour(messages)
      messages.group("EXTRACT(HOUR FROM posted_at)::int")
              .average(:engagement_score)
              .transform_values { |v| v&.round(2) }
              .sort.to_h
    end

    def aggregate_hourly_activity(profiles)
      hourly = Array.new(24, 0)
      profiles.where.not(activity_hourly: nil).pluck(:activity_hourly).each do |data|
        next unless data.is_a?(Hash) && data["hours"]
        Array(data["hours"]).each { |h| hourly[h["hour"].to_i] += h["count"].to_i if h["hour"] }
      end
      hourly.each_with_index.map { |count, hour| [hour, count] }.to_h
    end

    def best_windows(messages)
      by_hour = engagement_by_hour(messages)
      by_hour.sort_by { |_, v| -(v || 0) }.first(5).to_h
    end
  end
end
```

`app/services/growth/audience_analyzer.rb`:
```ruby
module Growth
  class AudienceAnalyzer
    def initialize(query)
      @query = query
    end

    def call
      profiles = MemberProfile.joins(:group_member_links)
                              .where(group_member_links: { discovered_group: @query.discovered_groups })
                              .humans

      {
        total_profiled: profiles.count,
        bot_count: MemberProfile.joins(:group_member_links)
                                .where(group_member_links: { discovered_group: @query.discovered_groups })
                                .bots.count,
        top_interests: aggregate_interests(profiles),
        languages: aggregate_field(profiles, :demographics, "language"),
        locations: aggregate_locations(profiles),
        age_ranges: aggregate_field(profiles, :demographics, "age_range"),
        political_compass: aggregate_beliefs(profiles)
      }
    end

    private

    def aggregate_interests(profiles)
      interest_counts = Hash.new(0)
      profiles.where.not(interests: nil).pluck(:interests).each do |interests|
        Array(interests).each do |i|
          interest_counts[i["name"]] += 1 if i["name"]
        end
      end
      interest_counts.sort_by { |_, v| -v }.first(20).to_h
    end

    def aggregate_field(profiles, column, key)
      profiles.where.not(column => nil).pluck(column).each_with_object(Hash.new(0)) do |data, counts|
        value = data.is_a?(Hash) ? data[key] : nil
        counts[value] += 1 if value
      end.sort_by { |_, v| -v }.to_h
    end

    def aggregate_locations(profiles)
      location_counts = Hash.new(0)
      profiles.where.not(demographics: nil).pluck(:demographics).each do |demo|
        Array(demo["locations"]).each do |loc|
          country = loc["country"]
          location_counts[country] += 1 if country
        end
      end
      location_counts.sort_by { |_, v| -v }.first(15).to_h
    end

    def aggregate_beliefs(profiles)
      lr_values = []
      al_values = []
      profiles.where.not(beliefs: nil).pluck(:beliefs).each do |b|
        next unless b.is_a?(Hash)
        lr_values << b["left_right"].to_f if b["left_right"]
        al_values << b["auth_lib"].to_f if b["auth_lib"]
      end

      {
        avg_left_right: lr_values.any? ? (lr_values.sum / lr_values.size).round(3) : nil,
        avg_auth_lib: al_values.any? ? (al_values.sum / al_values.size).round(3) : nil,
        sample_size: lr_values.size
      }
    end
  end
end
```

**Step 3: Implement analysis controller**

`app/controllers/dashboard/analyses_controller.rb`:
```ruby
module Dashboard
  class AnalysesController < ApplicationController
    def show
      @query = ResearchQuery.find(params[:research_query_id])
      @content = Growth::ContentAnalyzer.new(@query).call
      @timing = Growth::TimingAnalyzer.new(@query).call
      @audience = Growth::AudienceAnalyzer.new(@query).call
    end
  end
end
```

**Update routes** to nest analysis under research queries:
```ruby
namespace :dashboard do
  resources :research_queries, only: [:index, :new, :create, :show] do
    resource :analysis, only: [:show]
  end
  resources :groups, only: [:show]
  resources :reports, only: [:index, :show]
end
```

**Step 4: Implement view**

`show.html.erb` — three-section analysis page:
- **Content Analysis:** top words cloud/list, highest-engagement messages, engagement distribution
- **Timing Grid:** 24-hour × 7-day heatmap showing best posting windows, audience active hours overlay
- **Audience Profile:** interest rankings, language/location/age breakdowns, political compass average

**Step 5: Run tests**

```bash
bin/rails test
```

**Step 6: Commit**

```bash
git add -A
git commit -m "feat: add content, timing, and audience analysis services and views"
```

---

## Task 12: Reports Controller & Integration

**Files:**
- Create: `app/controllers/dashboard/reports_controller.rb`
- Create: `app/views/dashboard/reports/index.html.erb`
- Create: `app/views/dashboard/reports/show.html.erb`
- Create: `test/controllers/dashboard/reports_controller_test.rb`

**Context:** Reports are generated by me (Claude) reading the stored data and compiling strategy docs. This task creates the CRUD for viewing/storing them. Reports are stored as markdown in the `content` column with structured data in `data` jsonb.

**Step 1: Write test**

```ruby
require "test_helper"

class Dashboard::ReportsControllerTest < ActionDispatch::IntegrationTest
  test "index shows reports" do
    get dashboard_reports_path
    assert_response :success
  end

  test "show renders report content as html" do
    query = ResearchQuery.create!(topic: "test")
    report = query.analysis_reports.create!(
      report_type: "content_strategy",
      content: "## Post at 9am\n\nThis is the best time.",
      data: { best_hour: 9 }
    )
    get dashboard_report_path(report)
    assert_response :success
  end
end
```

**Step 2: Implement controller**

`app/controllers/dashboard/reports_controller.rb`:
```ruby
module Dashboard
  class ReportsController < ApplicationController
    def index
      @reports = AnalysisReport.includes(:research_query).order(created_at: :desc).limit(50)
    end

    def show
      @report = AnalysisReport.find(params[:id])
    end
  end
end
```

**Step 3: Implement views**

`index.html.erb` — table of reports with type badge, associated query, date
`show.html.erb` — renders report content (markdown rendered as HTML), plus structured data sidebar

**Step 4: Run all tests**

```bash
bin/rails test
```

**Step 5: Final commit**

```bash
git add -A
git commit -m "feat: add reports dashboard for viewing analysis documents"
```

---

## Task 13: API Endpoint for Report Creation

**Files:**
- Create: `app/controllers/api/v1/reports_controller.rb`
- Modify: `config/routes.rb`
- Create: `test/controllers/api/v1/reports_controller_test.rb`

**Context:** I (Claude) need a way to save compiled reports back into the system. A simple POST endpoint that accepts report_type, content, data, and research_query_id.

**Step 1: Write test**

```ruby
require "test_helper"

class Api::V1::ReportsControllerTest < ActionDispatch::IntegrationTest
  test "creates a report" do
    query = ResearchQuery.create!(topic: "test")

    post api_v1_reports_path, params: {
      research_query_id: query.id,
      report_type: "content_strategy",
      content: "## Strategy\n\nPost daily at 9am UTC",
      data: { best_hours: [9, 14, 18] }
    }, as: :json

    assert_response :created
    assert_equal 1, query.analysis_reports.count
  end
end
```

**Step 2: Implement**

`app/controllers/api/v1/reports_controller.rb`:
```ruby
module Api
  module V1
    class ReportsController < BaseController
      def create
        query = ResearchQuery.find(params[:research_query_id])
        report = query.analysis_reports.create!(
          report_type: params[:report_type],
          content: params[:content],
          data: params[:data]
        )
        render json: report, status: :created
      end
    end
  end
end
```

Add to routes inside `namespace :api` / `namespace :v1`:
```ruby
resources :reports, only: [:create]
```

**Step 3: Run tests**

```bash
bin/rails test
```

**Step 4: Commit**

```bash
git add -A
git commit -m "feat: add API endpoint for saving analysis reports"
```

---

## Task 14: Smoke Test & Polish

**Files:**
- Modify: `app/controllers/application_controller.rb`
- Verify: all routes render without error

**Step 1: Update ApplicationController**

Ensure it inherits from `ActionController::Base` (not `ActionController::API`):
```ruby
class ApplicationController < ActionController::Base
end
```

Ensure `Api::V1::BaseController` explicitly inherits from `ActionController::API`:
```ruby
module Api
  module V1
    class BaseController < ActionController::API
      # ... existing code unchanged
    end
  end
end
```

**Step 2: Run full test suite**

```bash
bin/rails test
bin/rails routes  # verify all routes
```

**Step 3: Manual smoke test**

```bash
bin/rails server
# Visit: http://localhost:3000 — should show research queries index
# Visit: http://localhost:3000/dashboard/research_queries/new — should show form
# Submit a query — should enqueue job and redirect to show page
```

**Step 4: Run linter and security**

```bash
bundle exec rubocop -a
bundle exec brakeman
```

**Step 5: Final commit**

```bash
git add -A
git commit -m "feat: complete Growth Intelligence Engine MVP"
```

---

## Execution Notes

- **API response shapes:** The VOX-LAB API response formats are assumed from endpoint naming. The services use safe navigation (`Array()`, `.to_i`, `&.`) so unexpected shapes won't crash — they'll just store less data.
- **Rate limiting:** No explicit rate limiting is built in yet. Solid Queue's sequential processing provides natural throttling. If API limits are hit, the `retry_on VoxLab::ApiError` in jobs handles backoff.
- **Member sampling:** `GroupHarvester::MEMBER_SAMPLE_SIZE = 50` limits API calls per group. Adjust as needed.
- **The Claude workflow:** After data is stored, I read from Postgres via `bin/rails runner` or `bin/rails console` to compile strategic reports, then save them via the POST `/api/v1/reports` endpoint.
