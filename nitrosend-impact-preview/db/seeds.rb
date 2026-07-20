# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
# Demo data matching the Impact Preview case study in docs/project-brief.md.
flow = CampaignFlow.find_or_create_by!(name: "Welcome flow") { |record| record.status = "live" }
step = flow.flow_steps.find_or_create_by!(position: 1) do |record|
  record.name = "Welcome delay"
  record.delay_hours = 72
end

if flow.contact_enrollments.none?
  entered_at = 12.hours.ago

  968.times do |index|
    risky = index < 184
    flow.contact_enrollments.create!(
      flow_step: step,
      external_contact_id: "active-#{index + 1}",
      status: "active",
      entered_step_at: entered_at,
      scheduled_send_at: entered_at + 72.hours,
      last_message_sent_at: risky ? entered_at : entered_at - 48.hours
    )
  end

  316.times do |index|
    flow.contact_enrollments.create!(
      flow_step: step,
      external_contact_id: "passed-#{index + 1}",
      status: "passed",
      entered_step_at: entered_at - 5.days,
      scheduled_send_at: entered_at - 2.days,
      last_message_sent_at: entered_at - 2.days
    )
  end
end

puts "Seeded #{flow.contact_enrollments.count} contacts for #{flow.name}."
