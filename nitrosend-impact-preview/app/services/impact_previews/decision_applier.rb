module ImpactPreviews
  class DecisionApplier
    class RiskAcknowledgementRequired < StandardError; end
    class AlreadyDecided < StandardError; end

    def initialize(preview:, choice:, actor: nil, note: nil, risk_acknowledged: false)
      @preview = preview
      @choice = choice
      @actor = actor
      @note = note
      @risk_acknowledged = ActiveModel::Type::Boolean.new.cast(risk_acknowledged) || false
    end

    def call
      ImpactPreview.transaction do
        preview.lock!
        raise AlreadyDecided, "preview has already been decided" if preview.impact_decision.present?
        if choice == "apply_all" && preview.risk_level == "high" && !risk_acknowledged
          raise RiskAcknowledgementRequired, "high-risk changes require explicit acknowledgement"
        end

        apply_choice!
        preview.create_impact_decision!(
          choice: choice,
          actor: actor,
          note: note,
          risk_acknowledged: risk_acknowledged
        )
      end
    end

    private

    attr_reader :preview, :choice, :actor, :note, :risk_acknowledged

    def apply_choice!
      case choice
      when "keep_original"
        preview.update!(status: "kept")
      when "future_contacts_only"
        preview.flow_step.update!(delay_hours: preview.proposed_delay_hours)
        preview.update!(status: "applied")
      when "request_safer_revision"
        preview.update!(status: "revision_requested")
      when "apply_all"
        apply_to_all_active_contacts!
        preview.update!(status: "applied")
      else
        raise ArgumentError, "unsupported decision"
      end
    end

    def apply_to_all_active_contacts!
      step = preview.flow_step
      step.update!(delay_hours: preview.proposed_delay_hours)
      step.contact_enrollments.active_at_step.find_each do |enrollment|
        next unless enrollment.entered_step_at

        enrollment.update!(scheduled_send_at: enrollment.entered_step_at + preview.proposed_delay_hours.hours)
      end
    end
  end
end
