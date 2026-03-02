class MemberProfileJob < ApplicationJob
  queue_as :low_priority

  def perform(member_profile_id)
    # Implemented in Task 7
  end
end
