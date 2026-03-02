class Reaction < ApplicationRecord
  belongs_to :message

  validates :emoji, presence: true
end
