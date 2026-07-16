# DEC-001: Use a bounded GOAL loop

- Date: 2026-07-13
- Status: ACCEPTED
- Context: The example has one deterministic deliverable and two automatable acceptance checks.
- Decision: Use `GOAL` mode with one task and one execution attempt.
- Alternatives: `TURN` would add unnecessary approval latency; `TIME` and `PROACTIVE` do not fit a one-off project.
- Evidence: Acceptance checks are deterministic local PowerShell operations.
- Consequences: The Agent may execute autonomously until both checks pass, but all global risk gates remain active.
- Approval: AUTO-REVERSIBLE
