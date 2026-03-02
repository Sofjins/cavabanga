class MemberProfile < ApplicationRecord
  has_many :group_member_links, dependent: :destroy
  has_many :discovered_groups, through: :group_member_links

  validates :vox_user_id, presence: true, uniqueness: true

  scope :humans, -> { where(is_bot: false) }
  scope :bots, -> { where(is_bot: true) }
end
