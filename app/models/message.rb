class Message < ApplicationRecord
  belongs_to :discovered_group
  has_many :reactions, dependent: :destroy

  validates :vox_message_id, presence: true

  scope :by_engagement, -> { order(engagement_score: :desc) }
  scope :recent, -> { order(posted_at: :desc) }
end
