module Api
  class ImpactPreviewsController < ApplicationController
    protect_from_forgery with: :null_session

    rescue_from ActiveRecord::RecordNotFound, with: :not_found
    rescue_from ActiveRecord::RecordInvalid, ArgumentError, with: :unprocessable_entity

    def create
      step = FlowStep.find(params.require(:flow_step_id))
      preview = ImpactPreviews::Calculator.new(
        flow_step: step,
        proposed_delay_hours: params.require(:proposed_delay_hours)
      ).call

      render json: serialize(preview), status: :created
    end

    def show
      render json: serialize(ImpactPreview.find(params[:id]))
    end

    private

    def serialize(preview)
      {
        id: preview.id,
        status: preview.status,
        flow: { id: preview.flow_step.campaign_flow_id, name: preview.flow_step.campaign_flow.name },
        step: { id: preview.flow_step_id, name: preview.flow_step.name },
        proposed_change: {
          type: "delay",
          from_hours: preview.original_delay_hours,
          to_hours: preview.proposed_delay_hours
        },
        impact: {
          contacts_affected: preview.contacts_affected,
          possible_double_sends: preview.possible_double_sends,
          contacts_past_step: preview.contacts_past_step,
          contacts_restarted: preview.contacts_restarted
        },
        risk: {
          level: preview.risk_level,
          summary: risk_summary(preview)
        },
        recommended_choice: preview.recommended_choice,
        choices: ImpactDecision::CHOICES,
        calculated_at: preview.calculated_at
      }
    end

    def risk_summary(preview)
      return "#{preview.possible_double_sends} contacts could receive two emails within 24 hours." if preview.possible_double_sends.positive?

      "No 24-hour double-send conflicts were detected."
    end

    def not_found(error)
      render json: { error: error.message }, status: :not_found
    end

    def unprocessable_entity(error)
      render json: { error: error.message }, status: :unprocessable_entity
    end
  end
end
