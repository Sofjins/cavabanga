class ResearchPipelineJob < ApplicationJob
  queue_as :default

  # Ensure VoxLab error classes are loaded
  VoxLab::Client

  retry_on VoxLab::ApiError, wait: :polynomially_longer, attempts: 3

  def perform(research_query_id)
    query = ResearchQuery.find(research_query_id)
    Growth::ResearchPipeline.new(query).call
  end
end
