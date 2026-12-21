import Foundation

protocol CreateItemListUseCase {
    func execute(
        description: String,
        date: Date,
        references: ItemListReferences
    ) async throws -> SDItemList
}

final class DefaultCreateItemListUseCase: CreateItemListUseCase {
    private let itemListRepository: ItemListRepository
    private let trace: EntryTrace

    init(itemListRepository: ItemListRepository, trace: EntryTrace) {
        self.itemListRepository = itemListRepository
        self.trace = trace
    }

    func execute(
        description: String,
        date: Date,
        references: ItemListReferences
    ) async throws -> SDItemList {
        trace.record(.emptyList, .started)
        return try await itemListRepository.createItemList(
            description: description,
            date: date,
            references: references
        )
    }
}

protocol CreateSingleEntryUseCase {
    func execute(
        description: String,
        amount: Decimal,
        date: Date,
        references: ItemListReferences,
        isPaid: Bool
    ) async throws -> SDItemList
}

final class DefaultCreateSingleEntryUseCase: CreateSingleEntryUseCase {
    private let itemListRepository: ItemListRepository
    private let trace: EntryTrace

    init(itemListRepository: ItemListRepository, trace: EntryTrace) {
        self.itemListRepository = itemListRepository
        self.trace = trace
    }

    func execute(
        description: String,
        amount: Decimal,
        date: Date,
        references: ItemListReferences,
        isPaid: Bool
    ) async throws -> SDItemList {
        trace.record(.single, .started)
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedDescription.isEmpty else {
            trace.record(.single, .validationFailed)
            throw ValidationError.invalidDescription
        }
        guard amount >= 0 else {
            trace.record(.single, .validationFailed)
            throw ValidationError.invalidAmount
        }

        return try await itemListRepository.createSingleEntry(
            description: trimmedDescription,
            amount: amount,
            date: date,
            references: references,
            isPaid: isPaid
        )
    }
}
