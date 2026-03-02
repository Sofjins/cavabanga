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
