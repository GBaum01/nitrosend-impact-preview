require "test_helper"

class ImpactPreviewDemoControllerTest < ActionDispatch::IntegrationTest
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

  test "shows an unstyled functional impact preview" do
    get root_url

    assert_response :success
    assert_select "h1", /Review the effect/
    assert_select "dd", text: "1", minimum: 2
    assert_select "form", count: 4
  end

  test "records a decision through the page" do
    preview = ImpactPreviews::Calculator.new(flow_step: @step, proposed_delay_hours: 24).call

    post impact_preview_demo_decision_url,
      params: { impact_preview_id: preview.id, choice: "keep_original" }

    assert_redirected_to root_path
    assert_equal "kept", preview.reload.status
  end
end
