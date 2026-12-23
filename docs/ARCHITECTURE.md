# OMONI architecture

## Objective

Keep business operations reliable, testable and reusable as OMONI evolves. A future voice interface, Siri or Shortcuts integration should use the same operations and data integrity rules as SwiftUI. This is a design direction, not a commitment to implement those interfaces now.

## Current structure

```text
SwiftUI view -> ViewModel -> UseCase -> Repository contract
                                ^             |
                                |             v
                     Future input adapter   Repository implementation
                     (voice / Shortcuts)      -> ModelContext / SwiftData

AppDIContainer composes dependencies.
```

The future adapter is conceptual. The existing app uses the SwiftData-based architecture documented in [START_HERE](START_HERE.md). The archived architecture guides describe earlier designs and are not current rules.

| Responsibility | Owner |
|---|---|
| Render state and forward user actions | SwiftUI views |
| Form state, selection, screen lifecycle, display mapping and UI submission coordination | ViewModels / presentation coordinators |
| Business validation, domain decisions and operation orchestration | Use cases and their shared domain rules |
| Fetch scope, relationship integrity, atomic saves, rollback and context ownership | Repositories |
| Construct and inject dependencies | AppDIContainer |

Read-only `@Query` in the existing picker pattern remains permitted. Repositories own direct ModelContext access for business operations. Respect the current actor isolation and avoid transferring context-bound objects across actors or contexts without an explicit contract.

The app deliberately shares SD* models across layers. This gives it a single source of truth but couples domain contracts to SwiftData types. See [ADR-0001](adr/0001-swiftdata-model-boundary.md). OMONI is layered and designed for reuse; it does not yet have a persistence-independent domain.

## Design for future entry points

For example, a future request to record a €2.50 coffee should produce explicit operation inputs (concept, amount, date and resolved references), then invoke the same use case as the regular form. The input adapter should interpret the interaction, ask for clarification or confirmation when necessary, and translate operation results into appropriate feedback. It must not bypass validation, group scoping or persistence rules, guess unresolved references, or report success before persistence completes.

The existing `DefaultCreateSingleEntryUseCase` takes a description, Decimal amount, date, ItemListReferences (IDs) and paid state. It validates the concept and amount before delegating to the repository. The repository checks the destination references and saves the list and item together. These are useful foundations, not proof of voice readiness: the current form still supplies some decisions such as decimal interpretation and initial paid state. OM-06 through OM-09 track related rule work; OM-19 tracks model identity between contexts.

OM-04 protects a single form from overlapping Save taps. A future retried external command will have a different lifecycle. Evaluate its retry and duplicate-command semantics when that entry point is designed; do not deduplicate separate intentional purchases by concept or amount.

New operations should use explicit typed inputs and predictable results/errors when needed, with dependencies injected and without relying on an active SwiftUI view or hidden selection state. Prefer IDs or small value inputs at new cross-context boundaries where justified. Do not copy every SD* model or introduce extra modules, protocols or command frameworks in anticipation of a hypothetical dependency.

Future adapters must preserve local-first data handling, resolve scope explicitly, avoid exposing financial details in logs, and obtain appropriate user confirmation for ambiguous or destructive actions. Lifecycle, authorization, privacy, localization and persistence behavior must be validated before any future integration is considered ready.

## Architecture review for every change

Adapt these questions to the scope of the PR:

- Is the change at the layer that owns the responsibility, without new view-side orchestration or direct persistence access?
- Can a new or changed business operation be invoked and tested without creating a SwiftUI view or a ViewModel? If not, is the dependency justified and any gap tracked?
- Are rules shared instead of duplicated, dependencies injected, and operation inputs, context ownership, errors and transaction boundaries clear?
- Do the relevant tests protect the behavior and important failure paths (including scope, rollback and retries where applicable)? Use real in-memory SwiftData for persistence tests.
- Is the design the simplest one that meets today's requirements while leaving a clear path for another entry point? Is out-of-scope debt recorded in the backlog instead of expanding the PR?

Record material architectural trade-offs in a short ADR when a lasting decision changes boundaries, ownership or dependencies. Use the existing [debt procedure](../backlog/operacion.md#registro-de-deuda-técnica) for follow-up work. An ADR records a decision and its consequences; it does not authorize implementation, migration, publication or a new feature.

## Evolution plan

Continue the existing checkpoint sequence: CP-01 data integrity, CP-02 presentation stability, CP-03 business rules and CP-04 technical maturity (see [production checkpoints](../backlog/releases.md)). OM-22 is a bounded assessment of multi-entry-point readiness within CP-04. Any implementation gaps found will become small separate tasks after prioritization. Voice implementation and a redesign of persistence are outside this cycle.
