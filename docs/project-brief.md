# Nitrosend Impact Preview

## Problem

Changing a live email campaign is different from editing a draft. Contacts may already be waiting at, approaching, or past the step being changed. A simple approval prompt confirms intent but does not explain who will be affected or reveal timing conflicts.

## Proposed feature

Impact Preview is an optional, contextual safeguard within Nitrosend's existing change flow. It would appear only when a user or AI agent proposes a mid-campaign change with meaningful consequences for contacts already moving through the flow.

The preview analyses the proposal, explains its consequences, highlights potential problems, and offers appropriately cautious next steps. Routine edits and changes to draft campaigns would not require this additional screen.

## Prototype scenario

Codex proposes changing a live welcome flow's delay from three days to one day.

The flow already contains 1,284 contacts. Impact Preview finds that:

- 968 contacts will receive their next email sooner.
- 184 contacts could receive two emails within 24 hours.
- 316 contacts have already passed the changed step.
- No contacts will restart the flow.

The user can keep the original delay, apply the change only to future contacts, ask Codex to resolve the conflict, or acknowledge the risk and apply the change anyway.

## Prototype boundary

The rendered interface represents this theoretical product moment using seeded data. It demonstrates the intended interaction and decision flow without connecting to a live Nitrosend campaign.
