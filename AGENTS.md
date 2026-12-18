# OMONI

Read docs/START_HERE.md first. Use omoni-session when available. Before SwiftUI work read docs/swiftui_data_flow_guide.md. Before changing persisted data or backups read docs/SWIFTDATA_MIGRATION_GUIDE.md and follow the migration workflow.

For backlog sessions follow [backlog/operacion.md](backlog/operacion.md). The same procedure applies to Codex and Claude. For other tasks follow the user's scope.

- Views render. ViewModels manage UI state. Use cases own business rules. Repositories own SwiftData access. Inject through AppDIContainer.
- Use SwiftDataTestContainer for repository tests. Add regression coverage for fixes.
- No local Xcode builds, simulator runs or launches. Report local checks separately from GitHub Actions and physical-device validation.
- No Git writes or publishing without explicit authorization. Never integrate or release during a backlog session. Leave unrelated user work intact.
