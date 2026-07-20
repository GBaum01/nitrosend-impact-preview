# Nitrosend Impact Preview

Impact Preview is a prototype of an optional review step for changes made to a live Nitrosend campaign.

It is not a standalone dashboard or a mandatory step for every edit. The interface would appear when a user or AI agent proposes a mid-campaign change that could affect contacts already moving through the flow.

This prototype models one example: shortening a welcome-flow delay from three days to one day. Before the change is applied, Impact Preview explains how many contacts would be affected, highlights the risk of overlapping sends, and offers safer alternatives.

The rendered page is a demonstration of that theoretical product moment. It uses seeded data rather than a live Nitrosend campaign, allowing the interaction and decision flow to be evaluated independently of a production integration.

## Why this feature

Editing a live campaign is different from editing a draft. Contacts may already be waiting at, approaching, or past the step being changed. A conventional confirmation dialog confirms intent but does not explain consequences.

Impact Preview adds context only when it is useful. It turns a risky approval moment into an informed decision by showing:

- the proposed change in plain language,
- the number of contacts affected,
- timing conflicts such as possible double-sends,
- contacts who have already passed the changed step,
- and safer ways to proceed.

## Demonstrated scenario

The seeded campaign contains 1,284 contacts. Shortening its delay from three days to one day produces the following preview:

- 968 contacts affected,
- 184 contacts at risk of receiving two emails within 24 hours,
- 316 contacts already past the changed step,
- and no contacts restarted.

The user can keep the original delay, apply the new delay only to future contacts, request a safer revision, or acknowledge the risk and apply the change anyway.

## Scope

This is a focused product prototype, not a production Nitrosend integration. The interface and Rails domain model demonstrate how the review experience could work, while seeded data provides a consistent scenario for evaluation.

The prototype does not connect to real Nitrosend accounts, modify live campaigns, or calculate impact from production customer data.

## Repository structure

- `docs/product-ux-review.md` contains the accompanying product and UX report.
- `docs/project-brief.md` describes the feature scenario and intended trigger.
- `nitrosend-impact-preview/` contains the Rails application, JSON endpoints, demo interface, seeds, and tests.

## Running locally

```powershell
cd nitrosend-impact-preview
bundle install
bundle exec rails db:prepare
bundle exec rails db:seed
bundle exec rails server
```

Then open `http://localhost:3000`.

Run the test suite with:

```powershell
bundle exec rails test
```
