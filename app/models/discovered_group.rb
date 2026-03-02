class DiscoveredGroup < ApplicationRecord
  belongs_to :research_query
  has_many :messages, dependent: :destroy
  has_many :group_member_links, dependent: :destroy
  has_many :member_profiles, through: :group_member_links

  validates :vox_group_id, presence: true

  scope :by_engagement, -> { order(engagement_score: :desc) }
  scope :by_growth, -> { order(growth_score: :desc) }
end
