class AnalysisReport < ApplicationRecord
  belongs_to :research_query

  validates :report_type, presence: true

  scope :by_type, ->(type) { where(report_type: type) }
end
