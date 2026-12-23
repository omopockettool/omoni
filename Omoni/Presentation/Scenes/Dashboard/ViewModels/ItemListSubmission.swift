import Observation

/// One submission per presented form, independent of option loading.
@MainActor
@Observable
final class ItemListSubmission {
    private(set) var isLocked = false

    @discardableResult
    func start(
        save: @escaping @MainActor () async -> SDItemList?,
        onSaved: (@MainActor (SDItemList) -> Void)?
    ) -> Task<Void, Never>? {
        guard !isLocked else { return nil }
        // Claim the tap synchronously, before another action can enqueue a save.
        isLocked = true
        return Task {
            guard let saved = await save() else {
                isLocked = false
                return
            }
            // The parent dismisses this form. Ignore taps during that transition.
            onSaved?(saved)
        }
    }
}
