import SwiftData
import XCTest
@testable import Omoni

@MainActor
final class ItemListContextIdentityTests: XCTestCase {
    private var store: SwiftDataTestContainer!
    private var repository: ItemListRepository!
    private var group: SDGroup!
    private var previous: SDItemList!
    private var previousItem: SDItem!
    private let date = Date(timeIntervalSince1970: 1_700_000_000)
    private let trace = EntryTrace { _, _ in }

    override func setUp() async throws {
        store = try SwiftDataTestContainer()
        store.context.autosaveEnabled = false
        repository = store.makeItemListRepository()
        group = try store.insertGroup()
        previous = try store.insertItemList(description: "Anterior", group: group)
        previousItem = try store.insertItem(description: "Pan", itemList: previous)
    }

    override func tearDown() {
        previousItem = nil
        previous = nil
        group = nil
        repository = nil
        store = nil
    }

    private var references: ItemListReferences {
        ItemListReferences(categoryId: nil, paymentMethodId: nil, groupId: group.id)
    }

    func testSingleEntryKeepsIdentityThroughEditAndDeletesItsItem() async throws {
        let create = DefaultCreateSingleEntryUseCase(itemListRepository: repository, trace: trace)
        let list = try await create.execute(
            description: "Café", amount: 2.50, date: date, references: references, isPaid: true
        )
        let item = try XCTUnwrap(list.singleEntryItem)
        XCTAssertTrue(item.modelContext === store.context)
        let listID = list.persistentModelID
        let itemID = item.persistentModelID
        try checkSaved(list, description: "Café", amount: 2.50)

        let update = DefaultUpdateSingleEntryUseCase(
            itemRepository: store.makeItemRepository(), itemListRepository: repository
        )
        _ = try await update.execute(
            itemList: list, description: "Desayuno", amount: 4, date: date,
            category: nil, paymentMethod: nil, group: group
        )
        XCTAssertEqual(list.persistentModelID, listID)
        XCTAssertEqual(list.singleEntryItem?.persistentModelID, itemID)
        try checkSaved(list, description: "Desayuno", amount: 4)
        try await deleteAndCheckRemainingData(id: list.id)
    }

    func testEmptyListKeepsIdentityThroughEditAndDeletion() async throws {
        let create = DefaultCreateItemListUseCase(itemListRepository: repository, trace: trace)
        let list = try await create.execute(description: "Compra", date: date, references: references)
        let listID = list.persistentModelID
        try checkSaved(list, description: "Compra", amount: nil)

        list.applyEdits(
            description: "Mercado", structure: .itemizedList, date: date,
            category: nil, paymentMethod: nil, group: group
        )
        try await DefaultUpdateItemListUseCase(itemListRepository: repository).execute(list)
        XCTAssertEqual(list.persistentModelID, listID)
        try checkSaved(list, description: "Mercado", amount: nil)
        try await deleteAndCheckRemainingData(id: list.id)
    }

    private func checkSaved(_ list: SDItemList, description: String, amount: Double?) throws {
        XCTAssertTrue(list.modelContext === store.context)
        // A fresh fetch at every stage keeps the caller's unsaved state out of the evidence.
        let reader = ModelContext(store.container)
        let lists = try reader.fetch(FetchDescriptor<SDItemList>())
        XCTAssertEqual(lists.count, 2)
        let saved = try XCTUnwrap(lists.first { $0.id == list.id })
        XCTAssertTrue(saved.modelContext === reader)
        XCTAssertEqual(saved.persistentModelID, list.persistentModelID)
        XCTAssertEqual(saved.group?.id, group.id)
        XCTAssertEqual(saved.itemListDescription, description)
        XCTAssertEqual(saved.isList, amount == nil)
        let items = try reader.fetch(FetchDescriptor<SDItem>())
        guard let amount else {
            XCTAssertTrue(saved.items.isEmpty)
            XCTAssertEqual(items.map(\.id), [previousItem.id])
            return
        }
        XCTAssertEqual(items.count, 2)
        XCTAssertEqual(saved.items.count, 1)
        let savedItem = try XCTUnwrap(saved.singleEntryItem)
        XCTAssertEqual(savedItem.persistentModelID, list.singleEntryItem?.persistentModelID)
        XCTAssertEqual(savedItem.itemList?.persistentModelID, saved.persistentModelID)
        XCTAssertEqual(savedItem.itemDescription, description)
        XCTAssertEqual(savedItem.amount, amount)
        XCTAssertTrue(savedItem.isPaid)
    }

    private func deleteAndCheckRemainingData(id: UUID) async throws {
        let previousID = previous.persistentModelID
        let previousItemID = previousItem.persistentModelID
        try await DefaultDeleteItemListUseCase(itemListRepository: repository).execute(id: id)
        let reader = ModelContext(store.container)
        let lists = try reader.fetch(FetchDescriptor<SDItemList>())
        let items = try reader.fetch(FetchDescriptor<SDItem>())
        XCTAssertEqual(lists.map(\.persistentModelID), [previousID])
        XCTAssertEqual(items.map(\.persistentModelID), [previousItemID])
        XCTAssertEqual(lists.first?.itemListDescription, "Anterior")
        XCTAssertEqual(items.first?.itemDescription, "Pan")
        XCTAssertEqual(items.first?.itemList?.persistentModelID, previousID)
    }
}
