class ImpactDecision < ApplicationRecord
  CHOICES = %w[keep_original future_contacts_only request_safer_revision apply_all].freeze

  belongs_to :impact_preview

  validates :choice, inclusion: { in: CHOICES }
  validates :impact_preview_id, uniqueness: true
end
