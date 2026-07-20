class ImpactPreviewDemoController < ApplicationController
  rescue_from ActiveRecord::RecordNotFound, with: :missing_demo_data
  rescue_from ImpactPreviews::DecisionApplier::RiskAcknowledgementRequired,
    with: :risk_acknowledgement_required

  def show
    @step = FlowStep.find_by!(name: "Welcome delay")
    @preview = ImpactPreviews::Calculator.new(
      flow_step: @step,
      proposed_delay_hours: 24
    ).call

    template = Rails.root.join("app/views/impact_preview_demo/show.html.erb").read
    render inline: template, type: :erb, layout: false
  end

  def decide
    preview = ImpactPreview.find(params.require(:impact_preview_id))
    decision = ImpactPreviews::DecisionApplier.new(
      preview: preview,
      choice: params.require(:choice),
      actor: "demo-user",
      risk_acknowledged: params[:risk_acknowledged]
    ).call

    redirect_to root_path, notice: "Decision recorded: #{decision.choice.humanize}."
  end

  private

  def missing_demo_data
    render plain: "Demo data is missing. Run: bundle exec rails db:seed", status: :service_unavailable
  end

  def risk_acknowledgement_required(error)
    redirect_to root_path, alert: error.message
  end
end
