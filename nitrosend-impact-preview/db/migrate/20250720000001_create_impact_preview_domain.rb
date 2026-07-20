class CreateImpactPreviewDomain < ActiveRecord::Migration[8.0]
  def change
    create_table :campaign_flows do |t|
      t.string :name, null: false
      t.string :status, null: false, default: "live"
      t.timestamps
    end

    create_table :flow_steps do |t|
      t.references :campaign_flow, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :position, null: false
      t.integer :delay_hours, null: false
      t.timestamps
    end
    add_index :flow_steps, [:campaign_flow_id, :position], unique: true

    create_table :contact_enrollments do |t|
      t.references :campaign_flow, null: false, foreign_key: true
      t.references :flow_step, null: false, foreign_key: true
      t.string :external_contact_id, null: false
      t.string :status, null: false, default: "active"
      t.datetime :entered_step_at
      t.datetime :scheduled_send_at
      t.datetime :last_message_sent_at
      t.timestamps
    end
    add_index :contact_enrollments,
      [:campaign_flow_id, :external_contact_id],
      unique: true,
      name: "index_enrollments_on_flow_and_external_contact"

    create_table :impact_previews do |t|
      t.references :flow_step, null: false, foreign_key: true
      t.integer :original_delay_hours, null: false
      t.integer :proposed_delay_hours, null: false
      t.integer :contacts_affected, null: false, default: 0
      t.integer :possible_double_sends, null: false, default: 0
      t.integer :contacts_past_step, null: false, default: 0
      t.integer :contacts_restarted, null: false, default: 0
      t.string :risk_level, null: false
      t.string :status, null: false, default: "pending"
      t.datetime :calculated_at, null: false
      t.timestamps
    end

    create_table :impact_decisions do |t|
      t.references :impact_preview, null: false, foreign_key: true, index: { unique: true }
      t.string :choice, null: false
      t.boolean :risk_acknowledged, null: false, default: false
      t.string :actor
      t.text :note
      t.timestamps
    end
  end
end
