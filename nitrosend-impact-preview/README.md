# Nitrosend Impact Preview backend

Rails JSON backend for previewing the effect of a delay change on contacts in a live email flow.

## Setup

```powershell
bin\setup
bin\rails db:seed
bin\rails server
```

The seed data matches the prototype brief: 1,284 contacts, 968 affected, 184 possible double-sends, and 316 already past the step.

## API

Create a preview:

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

For a high-risk `apply_all` decision, include `"risk_acknowledged":true`.

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...
