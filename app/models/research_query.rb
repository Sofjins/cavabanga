class ResearchQuery < ApplicationRecord
  has_many :discovered_groups, dependent: :destroy
  has_many :analysis_reports, dependent: :destroy

  enum :status, { pending: 0, running: 1, completed: 2, failed: 3 }

  validates :topic, presence: true

  scope :recent, -> { order(created_at: :desc) }
end
