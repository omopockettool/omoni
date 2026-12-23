# ADR-0001 — Retain the shared SwiftData model boundary

- Status: existing decision, documented for review on 2026-12-23.
- Context: the completed SwiftData migration removed separate domain entity mappings. START_HERE documents the resulting SD* model policy.

## Decision

Retain SD* as the single source of truth in the existing architecture. Business operations are exposed through use cases and repository contracts; repositories manage context access. Do not reintroduce duplicate entity hierarchies or a mapping layer merely to conform to a diagram of Clean Architecture.

For future entry points, prefer explicit operation parameters (values and IDs as appropriate) and introduce a small boundary type only when a concrete use case requires it. Evaluate lifecycle, context identity, isolation and result ownership rather than assuming an SD* object can travel freely between callers.

## Consequences

- Less mapping and synchronization overhead, and familiar SwiftData integration with SwiftUI.
- Domain contracts are not completely independent of persistence; shared models carry lifecycle and context constraints. Some operations may require narrower interfaces or value results when reused from another entry point.
- OM-19 covers current context identity risk; OM-22 assesses the readiness of the entry operation without UI and proposes any further bounded work.
- Revisit this decision if a concrete requirement such as cross-context execution, a different storage boundary or a second entry point exposes a verified limitation. Compare a targeted adapter/value boundary with wider decoupling before proposing a change.

This ADR records the current decision and its trade-offs. It does not authorize schema changes, migrations, bulk refactors or voice implementation.
