import OSLog

extension EntryTrace {
    static let system: EntryTrace = {
        #if DEBUG
        let creation = Logger(subsystem: "Omoni", category: "Entry.Creation")
        #endif
        let persistence = Logger(subsystem: "Omoni", category: "Entry.Persistence")

        return EntryTrace { kind, event in
            switch event {
            case .preSaveFailed, .rolledBack:
                persistence.error("\(kind.rawValue, privacy: .public) \(event.rawValue, privacy: .public)")
            #if DEBUG
            case .started, .validationFailed:
                creation.debug("\(kind.rawValue, privacy: .public) \(event.rawValue, privacy: .public)")
            case .saveAttempt, .saved:
                persistence.debug("\(kind.rawValue, privacy: .public) \(event.rawValue, privacy: .public)")
            #else
            default:
                break
            #endif
            }
        }
    }()
}
