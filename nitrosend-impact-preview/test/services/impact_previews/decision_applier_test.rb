require "test_helper"

class ImpactPreviews::DecisionApplierTest < ActiveSupport::TestCase
  setup do
    @flow = CampaignFlow.create!(name: "Welcome flow")
    @step = @flow.flow_steps.create!(name: "Welcome delay", position: 1, delay_hours: 72)
    @entered_at = Time.current.change(usec: 0)
    @enrollment = @flow.contact_enrollments.create!(
      flow_step: @step,
      external_contact_id: "contact-1",
      status: "active",
      entered_step_at: @entered_at,
      scheduled_send_at: @entered_at + 72.hours,
      last_message_sent_at: @entered_at
    )
    @preview = ImpactPreviews::Calculator.new(flow_step: @step, proposed_delay_hours: 24).call
  end

  test "future-only changes the default without rescheduling current contacts" do
    original_schedule = @enrollment.scheduled_send_at

    decision = apply("future_contacts_only")

    assert_equal "future_contacts_only", decision.choice
    assert_equal 24, @step.reload.delay_hours
    assert_equal original_schedule, @enrollment.reload.scheduled_send_at
    assert_equal "applied", @preview.reload.status
  end

  test "high-risk apply-all requires acknowledgement" do
    assert_raises(ImpactPreviews::DecisionApplier::RiskAcknowledgementRequired) { apply("apply_all") }

    assert_equal 72, @step.reload.delay_hours
    assert_nil @preview.reload.impact_decision
  end

  test "acknowledged apply-all reschedules active contacts" do
    apply("apply_all", risk_acknowledged: true)

    assert_equal 24, @step.reload.delay_hours
    assert_equal @entered_at + 24.hours, @enrollment.reload.scheduled_send_at
  end

  test "a preview can only be decided once" do
    apply("keep_original")

    assert_raises(ImpactPreviews::DecisionApplier::AlreadyDecided) { apply("request_safer_revision") }
  end

  private

  def apply(choice, risk_acknowledged: false)
    ImpactPreviews::DecisionApplier.new(
      preview: @preview,
      choice: choice,
      risk_acknowledged: risk_acknowledged
    ).call
  end
end
