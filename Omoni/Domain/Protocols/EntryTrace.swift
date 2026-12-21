/// Only fixed labels can cross the logging boundary.
struct EntryTrace: Sendable {
    enum Kind: String, Sendable {
        case single
        case emptyList
    }

    enum Event: String, Sendable {
        case started
        case validationFailed
        case preSaveFailed
        case saveAttempt
        case rolledBack
        case saved
    }

    let record: @Sendable (Kind, Event) -> Void
}
