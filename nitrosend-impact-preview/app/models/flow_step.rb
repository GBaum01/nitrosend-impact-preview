class FlowStep < ApplicationRecord
  belongs_to :campaign_flow
  has_many :contact_enrollments, dependent: :restrict_with_error
  has_many :impact_previews, dependent: :destroy

  validates :name, presence: true
  validates :position, numericality: { only_integer: true, greater_than: 0 }, uniqueness: { scope: :campaign_flow_id }
  validates :delay_hours, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
