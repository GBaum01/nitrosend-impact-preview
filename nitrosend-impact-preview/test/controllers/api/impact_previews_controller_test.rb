require "test_helper"

class Api::ImpactPreviewsControllerTest < ActionDispatch::IntegrationTest
  setup do
    flow = CampaignFlow.create!(name: "Welcome flow")
    @step = flow.flow_steps.create!(name: "Welcome delay", position: 1, delay_hours: 72)
    entered_at = Time.zone.parse("2026-07-20 09:00:00")
    flow.contact_enrollments.create!(
      flow_step: @step,
      external_contact_id: "contact-1",
      status: "active",
      entered_step_at: entered_at,
      scheduled_send_at: entered_at + 72.hours,
      last_message_sent_at: entered_at
    )
  end

  test "creates an impact preview as JSON" do
    post api_impact_previews_url,
      params: { flow_step_id: @step.id, proposed_delay_hours: 24 },
      as: :json

    assert_response :created
    body = response.parsed_body
    assert_equal({ "type" => "delay", "from_hours" => 72, "to_hours" => 24 }, body["proposed_change"])
    assert_equal 1, body.dig("impact", "contacts_affected")
    assert_equal 1, body.dig("impact", "possible_double_sends")
    assert_equal "high", body.dig("risk", "level")
    assert_equal "future_contacts_only", body["recommended_choice"]
  end

  test "records a safe decision" do
    preview = ImpactPreviews::Calculator.new(flow_step: @step, proposed_delay_hours: 24).call

    post api_impact_decisions_url,
      params: { impact_preview_id: preview.id, choice: "future_contacts_only", actor: "george" },
      as: :json

    assert_response :created
    assert_equal "applied", response.parsed_body["status"]
    assert_equal "george", preview.reload.impact_decision.actor
  end

  test "returns a validation error when high risk is not acknowledged" do
    preview = ImpactPreviews::Calculator.new(flow_step: @step, proposed_delay_hours: 24).call

    post api_impact_decisions_url,
      params: { impact_preview_id: preview.id, choice: "apply_all" },
      as: :json

    assert_response :unprocessable_entity
    assert_match(/acknowledgement/, response.parsed_body["error"])
  end
end
