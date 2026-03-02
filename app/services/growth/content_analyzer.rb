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
