# Nitrosend Impact Preview

Rails prototype for an optional impact-review step shown before a potentially risky change is applied to a live email campaign.

The demo models a welcome-flow delay changing from three days to one day. Seeded campaign data allows the application to calculate affected contacts, possible double-sends, contacts already past the step, and the relative risk of the proposal.

This application is a self-contained demonstration. It does not connect to Nitrosend or alter a real campaign.

## Setup

```powershell
bundle install
bundle exec rails db:prepare
bundle exec rails db:seed
bundle exec rails server
```

Open `http://localhost:3000`.

The seed data creates 1,284 contacts: 968 affected, 184 possible double-sends, 316 already past the changed step, and no restarted contacts.

## Tests

```powershell
bundle exec rails test
```

## API

Create an impact preview:

```http
POST /api/impact_previews
Content-Type: application/json

{"flow_step_id":1,"proposed_delay_hours":24}
```

Record one of `keep_original`, `future_contacts_only`, `request_safer_revision`, or `apply_all`:

```http
POST /api/impact_decisions
Content-Type: application/json

{"impact_preview_id":1,"choice":"future_contacts_only","actor":"demo-user"}
```

A high-risk `apply_all` decision also requires `"risk_acknowledged":true`.
