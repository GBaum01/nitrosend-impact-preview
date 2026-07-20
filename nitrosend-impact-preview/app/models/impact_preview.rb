class ImpactPreview < ApplicationRecord
  belongs_to :flow_step
  has_one :impact_decision, dependent: :destroy

  validates :original_delay_hours, :proposed_delay_hours,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :contacts_affected, :possible_double_sends, :contacts_past_step, :contacts_restarted,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :risk_level, inclusion: { in: %w[low medium high] }
  validates :status, inclusion: { in: %w[pending kept applied revision_requested] }

  def recommended_choice
    possible_double_sends.positive? ? "future_contacts_only" : "apply_all"
  end
end
