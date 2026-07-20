module ImpactPreviews
  class Calculator
    DOUBLE_SEND_WINDOW = 24.hours

    def initialize(flow_step:, proposed_delay_hours:)
      @flow_step = flow_step
      @proposed_delay_hours = Integer(proposed_delay_hours)
    end

    def call
      raise ArgumentError, "proposed delay must be non-negative" if proposed_delay_hours.negative?

      active = enrollments.active_at_step.to_a
      affected = active.select { |enrollment| affected?(enrollment) }
      double_sends = affected.count { |enrollment| double_send_risk?(enrollment) }

      flow_step.impact_previews.create!(
        original_delay_hours: flow_step.delay_hours,
        proposed_delay_hours: proposed_delay_hours,
        contacts_affected: affected.length,
        possible_double_sends: double_sends,
        contacts_past_step: enrollments.past_step.count,
        contacts_restarted: 0,
        risk_level: risk_level(double_sends, affected.length),
        calculated_at: Time.current
      )
    end

    private

    attr_reader :flow_step, :proposed_delay_hours

    def enrollments
      flow_step.contact_enrollments
    end

    def proposed_send_at(enrollment)
      enrollment.entered_step_at && enrollment.entered_step_at + proposed_delay_hours.hours
    end

    def affected?(enrollment)
      proposed_at = proposed_send_at(enrollment)
      proposed_at.present? && enrollment.scheduled_send_at.present? && proposed_at < enrollment.scheduled_send_at
    end

    def double_send_risk?(enrollment)
      proposed_at = proposed_send_at(enrollment)
      last_sent_at = enrollment.last_message_sent_at
      return false if proposed_at.nil? || last_sent_at.nil?

      proposed_at >= last_sent_at && proposed_at - last_sent_at <= DOUBLE_SEND_WINDOW
    end

    def risk_level(double_sends, affected_count)
      return "high" if double_sends.positive?
      return "medium" if affected_count.positive?

      "low"
    end
  end
end
