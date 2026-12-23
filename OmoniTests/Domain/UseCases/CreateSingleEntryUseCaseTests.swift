import os
import SwiftData
import XCTest
@testable import Omoni

@MainActor
final class CreateSingleEntryUseCaseTests: XCTestCase {
    private var store: SwiftDataTestContainer!
    private var useCase: DefaultCreateSingleEntryUseCase!
    private var group: SDGroup!
    private var category: SDCategory!
    private var paymentMethod: SDPaymentMethod!
    private let entryDate = Date(timeIntervalSince1970: 1_700_000_000)

    private let events = OSAllocatedUnfairLock(initialState: [String]())

    private var trace: EntryTrace {
        EntryTrace { [events] kind, event in
            events.withLock { $0.append("\(kind.rawValue) \(event.rawValue)") }
        }
    }

    private var messages: [String] {
        events.withLock { $0 }
    }

    override func setUp() async throws {
        store = try SwiftDataTestContainer()
        useCase = DefaultCreateSingleEntryUseCase(
            itemListRepository: store.makeItemListRepository(trace: trace),
            trace: trace
        )
        group = try store.insertGroup()
        category = try store.insertCategory(name: "Comida", group: group)
        paymentMethod = SDPaymentMethod(name: "Tarjeta")
        paymentMethod.group = group
        store.context.insert(paymentMethod)
        try store.context.save()
    }

    override func tearDown() {
        paymentMethod = nil
        category = nil
        group = nil
        useCase = nil
        store = nil
    }

    func testPaidEntryPersistsAsOneListAndOneItem() async throws {
        try await checkPersistedEntry(isPaid: true)
        XCTAssertEqual(messages, ["single started", "single saveAttempt", "single saved"])
    }

    func testPendingEntryPersistsAsOneListAndOneItem() async throws {
        try await checkPersistedEntry(isPaid: false)
    }

    func testBlankDescriptionRejectsEntryWithoutSaving() async throws {
        do {
            _ = try await create(description: " \n\t ")
            XCTFail("Expected invalidDescription")
        } catch ValidationError.invalidDescription {}
        XCTAssertEqual(messages, ["single started", "single validationFailed"])
        try checkEmptyStore()
    }

    func testNegativeAmountRejectsEntryWithoutSaving() async throws {
        do {
            _ = try await create(amount: -1)
            XCTFail("Expected invalidAmount")
        } catch ValidationError.invalidAmount {}
        XCTAssertEqual(messages, ["single started", "single validationFailed"])
        try checkEmptyStore()
    }

    func testFailureBeforeSaveLeavesNoEntryAndRetrySavesExactlyOne() async throws {
        enum InjectedFailure: Error { case beforeSave }
        var shouldFail = true
        let repository = DefaultItemListRepository(context: store.context, trace: trace) {
            if shouldFail {
                shouldFail = false
                throw InjectedFailure.beforeSave
            }
        }
        useCase = DefaultCreateSingleEntryUseCase(itemListRepository: repository, trace: trace)
        store.context.autosaveEnabled = false
        let unrelated = try store.insertGroup(name: "Original")
        unrelated.name = "Unsaved"

        do {
            _ = try await create()
            XCTFail("Expected failure before save")
        } catch InjectedFailure.beforeSave {}
        let failed = ["single started", "single preSaveFailed", "single rolledBack"]
        XCTAssertEqual(messages, failed)
        try checkEmptyStore()
        XCTAssertEqual(unrelated.name, "Unsaved")
        XCTAssertTrue(store.context.hasChanges)

        try await checkPersistedEntry(isPaid: false)
        XCTAssertEqual(messages, failed + ["single started", "single saveAttempt", "single saved"])
        XCTAssertEqual(unrelated.name, "Unsaved")
        XCTAssertTrue(store.context.hasChanges)
        let reader = ModelContext(store.container)
        let groups = try reader.fetch(FetchDescriptor<SDGroup>())
        XCTAssertEqual(groups.first { $0.id == unrelated.id }?.name, "Original")
    }

    func testMissingReferenceFailsBeforeAnyWrite() async throws {
        do {
            _ = try await createList.execute(
                description: "Compra",
                date: entryDate,
                references: ItemListReferences(categoryId: UUID(), paymentMethodId: nil, groupId: group.id)
            )
            XCTFail("Expected missing category")
        } catch RepositoryError.notFound {}
        XCTAssertEqual(messages, ["emptyList started", "emptyList preSaveFailed"])
        try checkEmptyStore()
    }

    private var createList: DefaultCreateItemListUseCase {
        DefaultCreateItemListUseCase(
            itemListRepository: store.makeItemListRepository(trace: trace),
            trace: trace
        )
    }

    func testItemizedListCanStartEmptyAndReceiveItems() async throws {
        let list = try await createList.execute(
            description: "Compra",
            date: entryDate,
            references: ItemListReferences(categoryId: nil, paymentMethodId: nil, groupId: group.id)
        )
        XCTAssertEqual(messages, ["emptyList started", "emptyList saveAttempt", "emptyList saved"])
        XCTAssertTrue(list.modelContext === store.context)
        let reader = ModelContext(store.container)
        let empty = try XCTUnwrap(reader.fetch(FetchDescriptor<SDItemList>()).first)
        XCTAssertEqual(empty.id, list.id)
        XCTAssertEqual(empty.isList, true)
        XCTAssertTrue(empty.items.isEmpty)

        let items = store.makeItemRepository()
        for name in ["Pan", "Leche"] {
            _ = try await items.createItem(
                description: name,
                amount: 1,
                quantity: 1,
                itemListId: list.id,
                isPaid: false
            )
        }
        let reopened = ModelContext(store.container)
        let saved = try XCTUnwrap(reopened.fetch(FetchDescriptor<SDItemList>()).first)
        XCTAssertEqual(saved.items.map(\.itemDescription).sorted(), ["Leche", "Pan"])
    }

    private func create(
        description: String = "  Café\n",
        amount: Decimal = 2.50,
        isPaid: Bool = false
    ) async throws -> SDItemList {
        try await useCase.execute(
            description: description,
            amount: amount,
            date: entryDate,
            references: ItemListReferences(
                categoryId: category.id,
                paymentMethodId: paymentMethod.id,
                groupId: group.id
            ),
            isPaid: isPaid
        )
    }

    private func checkPersistedEntry(isPaid: Bool) async throws {
        let created = try await create(isPaid: isPaid)
        XCTAssertTrue(created.modelContext === store.context)
        XCTAssertEqual(created.items.count, 1)
        let reader = ModelContext(store.container)
        let lists = try reader.fetch(FetchDescriptor<SDItemList>())
        let items = try reader.fetch(FetchDescriptor<SDItem>())
        XCTAssertEqual(lists.count, 1)
        XCTAssertEqual(items.count, 1)
        let list = try XCTUnwrap(lists.first)
        let item = try XCTUnwrap(items.first)

        XCTAssertEqual(list.id, created.id)
        XCTAssertEqual(list.isList, false)
        XCTAssertEqual(list.itemListDescription, "Café")
        XCTAssertEqual(list.date, entryDate)
        XCTAssertEqual(list.group?.id, group.id)
        XCTAssertEqual(list.category?.id, category.id)
        XCTAssertEqual(list.paymentMethod?.id, paymentMethod.id)
        XCTAssertEqual(list.items.map(\.id), [item.id])
        XCTAssertEqual(item.itemList?.id, list.id)
        XCTAssertEqual(item.itemDescription, "Café")
        XCTAssertEqual(item.amount, 2.50)
        XCTAssertEqual(item.quantity, 1)
        XCTAssertEqual(item.isPaid, isPaid)
    }

    private func checkEmptyStore() throws {
        let reader = ModelContext(store.container)
        XCTAssertEqual(try reader.fetchCount(FetchDescriptor<SDItemList>()), 0)
        XCTAssertEqual(try reader.fetchCount(FetchDescriptor<SDItem>()), 0)
    }
}
