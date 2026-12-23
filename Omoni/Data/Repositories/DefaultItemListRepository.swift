import Foundation
import SwiftData

@MainActor
final class DefaultItemListRepository: ItemListRepository {
    private let context: ModelContext
    private let trace: EntryTrace
    private let beforeSingleEntrySave: () throws -> Void

    init(context: ModelContext, trace: EntryTrace, beforeSingleEntrySave: @escaping () throws -> Void = {}) {
        self.context = context
        self.trace = trace
        self.beforeSingleEntrySave = beforeSingleEntrySave
    }

    func fetchItemLists(forGroupId groupId: UUID) async throws -> [SDItemList] {
        let targetGroupId = groupId
        let descriptor = FetchDescriptor<SDItemList>(
            predicate: #Predicate { $0.group?.id == targetGroupId },
            sortBy: [SortDescriptor(\.date, order: .reverse), SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    func createItemList(
        description: String,
        date: Date,
        references: ItemListReferences
    ) async throws -> SDItemList {
        try saveList(description: description, date: date, references: references)
    }

    func createSingleEntry(
        description: String,
        amount: Decimal,
        date: Date,
        references: ItemListReferences,
        isPaid: Bool
    ) async throws -> SDItemList {
        let item = SDItem(
            itemDescription: description,
            amount: Double(truncating: amount as NSDecimalNumber),
            quantity: 1,
            isPaid: isPaid
        )
        return try saveList(
            description: description,
            date: date,
            references: references,
            item: item
        )
    }

    private func saveList(
        description: String,
        date: Date,
        references: ItemListReferences,
        item: SDItem? = nil
    ) throws -> SDItemList {
        // Saving or rolling back this entry must not affect pending edits in the caller's context.
        let writer = ModelContext(context.container)
        writer.autosaveEnabled = false
        let kind: EntryTrace.Kind = item == nil ? .emptyList : .single
        let itemList: SDItemList
        do {
            itemList = try insertList(
                description: description,
                date: date,
                references: references,
                isList: item == nil,
                in: writer
            )
            if let item {
                writer.insert(item)
                item.itemList = itemList
                itemList.touch()
                try beforeSingleEntrySave()
            }
        } catch {
            trace.record(kind, .preSaveFailed)
            if writer.hasChanges {
                writer.rollback()
                trace.record(kind, .rolledBack)
            }
            throw error
        }

        trace.record(kind, .saveAttempt)
        do {
            try writer.save()
        } catch {
            writer.rollback()
            trace.record(kind, .rolledBack)
            throw error
        }
        trace.record(kind, .saved)

        // Hand the saved identity back to the context used for subsequent edits.
        return context.model(for: itemList.persistentModelID) as? SDItemList ?? itemList
    }

    private func insertList(
        description: String,
        date: Date,
        references: ItemListReferences,
        isList: Bool,
        in writer: ModelContext
    ) throws -> SDItemList {
        let group = try references.groupId.map { targetId in
            let descriptor = FetchDescriptor<SDGroup>(predicate: #Predicate { $0.id == targetId })
            guard let group = try writer.fetch(descriptor).first else {
                throw RepositoryError.notFound
            }
            return group
        }
        // Without a destination group, only ungrouped references are valid.
        let category = try references.categoryId.map { targetId in
            let descriptor = FetchDescriptor<SDCategory>(predicate: #Predicate { $0.id == targetId })
            guard let category = try writer.fetch(descriptor).first,
                  category.group?.id == references.groupId else {
                throw RepositoryError.notFound
            }
            return category
        }
        let paymentMethod = try references.paymentMethodId.map { targetId in
            let descriptor = FetchDescriptor<SDPaymentMethod>(predicate: #Predicate { $0.id == targetId })
            guard let paymentMethod = try writer.fetch(descriptor).first,
                  paymentMethod.group?.id == references.groupId else {
                throw RepositoryError.notFound
            }
            return paymentMethod
        }

        let itemList = SDItemList(itemListDescription: description, isList: isList, date: date)
        writer.insert(itemList)
        itemList.group = group
        itemList.category = category
        itemList.paymentMethod = paymentMethod
        return itemList
    }

    func updateItemList(_ itemList: SDItemList) async throws {
        guard context.hasChanges else { return }
        itemList.touch()
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    func deleteItemList(id: UUID) async throws {
        let targetId = id
        let descriptor = FetchDescriptor<SDItemList>(predicate: #Predicate { $0.id == targetId })
        guard let itemList = try context.fetch(descriptor).first else {
            throw RepositoryError.notFound
        }
        context.delete(itemList)
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
