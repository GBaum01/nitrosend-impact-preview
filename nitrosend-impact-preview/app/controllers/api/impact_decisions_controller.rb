module Api
  class ImpactDecisionsController < ApplicationController
    protect_from_forgery with: :null_session

    rescue_from ActiveRecord::RecordNotFound, with: :not_found
    rescue_from ActiveRecord::RecordInvalid, ArgumentError,
      ImpactPreviews::DecisionApplier::RiskAcknowledgementRequired,
      ImpactPreviews::DecisionApplier::AlreadyDecided,
      with: :unprocessable_entity

    def create
      preview = ImpactPreview.find(params.require(:impact_preview_id))
      decision = ImpactPreviews::DecisionApplier.new(
        preview:,
        choice: params.require(:choice),
        actor: params[:actor],
        note: params[:note],
        risk_acknowledged: params[:risk_acknowledged]
      ).call

      render json: {
        id: decision.id,
        impact_preview_id: decision.impact_preview_id,
        choice: decision.choice,
        status: decision.impact_preview.status,
        risk_acknowledged: decision.risk_acknowledged,
        decided_at: decision.created_at
      }, status: :created
    end

    private

    def not_found(error)
      render json: { error: error.message }, status: :not_found
    end

    def unprocessable_entity(error)
      render json: { error: error.message }, status: :unprocessable_entity
    end
  end
end
