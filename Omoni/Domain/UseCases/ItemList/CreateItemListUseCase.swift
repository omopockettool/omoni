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

    init(itemListRepository: ItemListRepository) {
        self.itemListRepository = itemListRepository
    }

    func execute(
        description: String,
        date: Date,
        references: ItemListReferences
    ) async throws -> SDItemList {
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

    init(itemListRepository: ItemListRepository) {
        self.itemListRepository = itemListRepository
    }

    func execute(
        description: String,
        amount: Decimal,
        date: Date,
        references: ItemListReferences,
        isPaid: Bool
    ) async throws -> SDItemList {
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedDescription.isEmpty else { throw ValidationError.invalidDescription }
        guard amount >= 0 else { throw ValidationError.invalidAmount }

        return try await itemListRepository.createSingleEntry(
            description: trimmedDescription,
            amount: amount,
            date: date,
            references: references,
            isPaid: isPaid
        )
    }
}
