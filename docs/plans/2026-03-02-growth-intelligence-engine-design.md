# Growth Intelligence Engine — Design Document

**Date:** 2026-03-02
**Status:** Approved
**Scope:** Rails backend + dashboard for reverse-engineering Telegram channel growth via VOX-LAB API

## Problem

Understand what makes Telegram channels grow organically — what content gets engagement, what timing works, what audiences respond to, and how to replicate growth patterns for any product (starting with AI wellness / time tracking apps).

## Architecture

### System Overview

```
┌─────────────────────────────────────────────────┐
│  Dashboard (Rails Views)                         │
│  • Query input (topic/prompt)                    │
│  • Research history                              │
│  • Channel rankings by growth/engagement         │
│  • Content heatmap                               │
│  • Timing grid (best hours/days)                 │
│  • Audience composite profiles                   │
└──────────────────┬──────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────┐
│  Rails Backend                                   │
│  • Research pipeline orchestrator                │
│  • VOX-LAB API client (existing)                 │
│  • Data normalization & storage                  │
│  • Pattern analysis engine                       │
│  • Background job processing (Solid Queue)       │
└──────────────────┬──────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────┐
│  PostgreSQL                                      │
│  • Research queries & status                     │
│  • Discovered groups & snapshots                 │
│  • Messages & reactions                          │
│  • Member profiles & activity patterns           │
│  • Growth events & analysis reports              │
└──────────────────┬──────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────┐
│  VOX-LAB API                                     │
│  • search_text — discover content by topic       │
│  • group / group_messages / group_members         │
│  • post_reactions — engagement data              │
│  • user_report / user_activity_* — demographics  │
│  • ai_analytics / custom_report — AI analysis    │
│  • cosine_similarity — find similar channels     │
│  • user_first_message_date — growth timing       │
└─────────────────────────────────────────────────┘
```

### Data Pipeline (per research query)

1. User enters topic (e.g. "AI wellness app")
2. `search_text` finds top-engaged messages across Telegram on that topic
3. Extract unique group_ids from search results
4. Per discovered group (via background jobs, parallel):
   - `group()` — metadata, member count, description
   - `group_messages()` — recent content
   - `group_members()` — member list (sampled if large)
   - `ai_analytics("group", group_id)` — AI behavioral report
5. Per top-engaged message:
   - `post_reactions(group_id, post_id)` — reaction time series + emoji breakdown
6. Per sampled member (top engagers):
   - `user_report(user_id)` — demographics, interests, beliefs, political compass
   - `user_activity_hourly(user_id)` — when they're online
   - `user_activity_weekly(user_id)` — day-of-week patterns
   - `user_first_message_date(user_id)` — when they joined (growth curve data)
7. Store all results in Postgres
8. Run analysis passes to derive patterns

### Database Schema

#### research_queries
- `id`, `topic` (text), `status` (enum: pending/running/completed/failed)
- `query_params` (jsonb), `results_summary` (jsonb)
- `created_at`, `completed_at`

#### discovered_groups
- `id`, `research_query_id` (FK), `vox_group_id` (bigint, indexed)
- `name`, `description`, `member_count` (integer)
- `group_type`, `metadata` (jsonb)
- `growth_score` (float), `engagement_score` (float)

#### messages
- `id`, `discovered_group_id` (FK), `vox_message_id` (bigint)
- `content` (text), `posted_at` (timestamp)
- `reaction_count` (integer), `reply_count` (integer)
- `engagement_score` (float)
- `metadata` (jsonb)

#### reactions
- `id`, `message_id` (FK)
- `emoji` (string), `count` (integer)
- `time_series` (jsonb) — reaction velocity data
- `first_reaction_at`, `peak_reaction_at`

#### member_profiles
- `id`, `vox_user_id` (bigint, indexed)
- `demographics` (jsonb) — age, gender, language, location
- `interests` (jsonb) — interests with probabilities
- `beliefs` (jsonb) — political compass, beliefs
- `is_bot` (boolean)
- `activity_hourly` (jsonb), `activity_weekly` (jsonb)
- `first_message_date` (timestamp), `registration_date` (timestamp)

#### group_member_links
- `discovered_group_id` (FK), `member_profile_id` (FK)
- `first_seen_at`, `engagement_level` (string)

#### analysis_reports
- `id`, `research_query_id` (FK)
- `report_type` (string) — content_strategy, timing, audience, growth_playbook
- `content` (text) — compiled analysis/strategy
- `data` (jsonb) — structured findings
- `created_at`

### Dashboard Pages

1. **Home / New Query** — input field, recent queries list
2. **Query Detail** — pipeline status, discovered channels, key metrics
3. **Channel Detail** — messages ranked by engagement, member demographics, growth curve
4. **Content Analysis** — cross-channel content patterns, word/topic engagement heatmap
5. **Timing Analysis** — hourly/daily engagement grid, best posting windows
6. **Audience Profile** — composite demographic/psychographic profile of engaged users
7. **Reports** — stored analysis reports (generated via CLI/conversation)

### Key Analysis Outputs

When I read the stored data, I compile:

1. **Content Strategy** — what topics, formats, tones get highest engagement
2. **Posting Schedule** — optimal hours and days based on audience activity
3. **Audience Targeting** — who to reach, their interests, where they hang out
4. **Growth Playbook** — how similar channels scaled, inflection point triggers
5. **Post Drafts** — actual content optimized for discovered patterns
6. **Competitive Map** — similar channels, their strengths/weaknesses
7. **Engagement Mechanics** — what drives shares, reactions, subscriptions

### Tech Decisions

- **Background jobs:** Solid Queue (already in Gemfile) — pipeline steps run async
- **Frontend:** Rails views with Turbo/Stimulus, dark theme matching existing api-overview.html
- **No JS framework** — keep it simple, server-rendered with Turbo for interactivity
- **Rate limiting:** Respect VOX-LAB API limits, queue jobs with delays
- **Caching:** Solid Cache for repeated API lookups (user profiles don't change fast)

### Constraints

- VOX-LAB API rate limits (unknown exact limits, build with backoff)
- Some groups may be private/inaccessible
- Member sampling needed for large groups (>1000 members)
- AI analysis endpoints may be slow — run async, show progress
