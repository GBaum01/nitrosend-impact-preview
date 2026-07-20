# Nitrosend Impact Preview

## Problem

When an AI agent changes a live email flow, users need to understand what will happen before the change is applied. A simple approval prompt may not explain which contacts will be affected or reveal timing conflicts.

## Proposed feature

Impact Preview expands Nitrosend’s existing approval process. It analyses a proposed change, explains its consequences and highlights potential problems. The user can apply the change, reject it or ask the agent to revise it.

## Prototype scenario

Codex proposes changing a live welcome flow’s delay from three days to one day.

The flow already contains 1,284 contacts. Impact Preview finds that:

- 968 contacts will receive their next email sooner.
- 184 contacts could receive two emails within 24 hours.
- 316 contacts have already passed the changed step.
- No contacts will restart the flow.

The user can keep the original delay, apply the change only to future contacts, ask Codex to resolve the conflict or apply the change anyway.