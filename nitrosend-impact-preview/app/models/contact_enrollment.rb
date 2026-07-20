class ContactEnrollment < ApplicationRecord
  belongs_to :campaign_flow
  belongs_to :flow_step

  scope :active_at_step, -> { where(status: "active") }
  scope :past_step, -> { where(status: "passed") }

  validates :external_contact_id, presence: true, uniqueness: { scope: :campaign_flow_id }
  validates :status, inclusion: { in: %w[active passed exited] }
  validate :step_belongs_to_flow

  private

  def step_belongs_to_flow
    return if flow_step.nil? || campaign_flow.nil? || flow_step.campaign_flow_id == campaign_flow_id

    errors.add(:flow_step, "must belong to the same campaign flow")
  end
end
