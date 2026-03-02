class MemberProfileJob < ApplicationJob
  queue_as :low_priority

  # Ensure VoxLab error classes are loaded
  VoxLab::Client

  retry_on VoxLab::ApiError, wait: :polynomially_longer, attempts: 3

  def perform(member_profile_id)
    profile = MemberProfile.find(member_profile_id)
    Growth::MemberProfiler.new(profile).call
  end
end
