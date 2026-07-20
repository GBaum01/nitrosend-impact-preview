class CampaignFlow < ApplicationRecord
  has_many :flow_steps, dependent: :destroy
  has_many :contact_enrollments, dependent: :destroy

  validates :name, presence: true
  validates :status, inclusion: { in: %w[draft live paused archived] }
end
