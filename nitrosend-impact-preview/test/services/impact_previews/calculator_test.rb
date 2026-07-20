require "test_helper"

class ImpactPreviews::CalculatorTest < ActiveSupport::TestCase
  setup do
    @flow = CampaignFlow.create!(name: "Welcome flow")
    @step = @flow.flow_steps.create!(name: "Welcome delay", position: 1, delay_hours: 72)
    @entered_at = Time.zone.parse("2026-07-20 09:00:00")
  end

  test "calculates affected, double-send, and passed contact counts" do
    create_enrollment("risky", status: "active", last_sent_at: @entered_at)
    create_enrollment("safe", status: "active", last_sent_at: @entered_at - 48.hours)
    create_enrollment("passed", status: "passed")

    preview = ImpactPreviews::Calculator.new(flow_step: @step, proposed_delay_hours: 24).call

    assert_equal 2, preview.contacts_affected
    assert_equal 1, preview.possible_double_sends
    assert_equal 1, preview.contacts_past_step
    assert_equal 0, preview.contacts_restarted
    assert_equal "high", preview.risk_level
    assert_equal "future_contacts_only", preview.recommended_choice
  end

  test "rejects a negative delay" do
    assert_raises(ArgumentError) do
      ImpactPreviews::Calculator.new(flow_step: @step, proposed_delay_hours: -1).call
    end
  end

  private

  def create_enrollment(id, status:, last_sent_at: nil)
    @flow.contact_enrollments.create!(
      flow_step: @step,
      external_contact_id: id,
      status: status,
      entered_step_at: @entered_at,
      scheduled_send_at: @entered_at + 72.hours,
      last_message_sent_at: last_sent_at
    )
  end
end
