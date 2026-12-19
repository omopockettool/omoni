import Foundation

struct ItemListReferences {
    let categoryId: UUID?
    let paymentMethodId: UUID?
    let groupId: UUID?
}

@MainActor
protocol ItemListRepository {
    func fetchItemLists(forGroupId groupId: UUID) async throws -> [SDItemList]
    func createItemList(
        description: String,
        date: Date,
        references: ItemListReferences
    ) async throws -> SDItemList
    func createSingleEntry(
        description: String,
        amount: Decimal,
        date: Date,
        references: ItemListReferences,
        isPaid: Bool
    ) async throws -> SDItemList
    func updateItemList(_ itemList: SDItemList) async throws
    func deleteItemList(id: UUID) async throws
}
