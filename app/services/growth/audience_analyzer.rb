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
          interest_counts[i["interest"]] += 1 if i["interest"]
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
          location = loc.is_a?(Hash) ? loc["country"] : loc
          location_counts[location] += 1 if location.present?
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
        al_values << b["authoritarian_libertarian"].to_f if b["authoritarian_libertarian"]
      end

      {
        avg_left_right: lr_values.any? ? (lr_values.sum / lr_values.size).round(3) : nil,
        avg_auth_lib: al_values.any? ? (al_values.sum / al_values.size).round(3) : nil,
        sample_size: lr_values.size
      }
    end
  end
end
