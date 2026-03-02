class GroupHarvestJob < ApplicationJob
  queue_as :default

  # Ensure VoxLab error classes are loaded
  VoxLab::Client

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
