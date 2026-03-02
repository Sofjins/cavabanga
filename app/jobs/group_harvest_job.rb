class GroupHarvestJob < ApplicationJob
  queue_as :default

  def perform(discovered_group_id)
    # Implemented in Task 7
  end
end
