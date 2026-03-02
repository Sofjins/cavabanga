class GroupMemberLink < ApplicationRecord
  belongs_to :discovered_group
  belongs_to :member_profile
end
