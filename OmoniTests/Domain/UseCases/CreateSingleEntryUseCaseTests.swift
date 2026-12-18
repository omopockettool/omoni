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

    override func setUp() async throws {
        store = try SwiftDataTestContainer()
        useCase = DefaultCreateSingleEntryUseCase(
            itemListRepository: store.makeItemListRepository(),
            itemRepository: store.makeItemRepository()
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
    }

    func testPendingEntryPersistsAsOneListAndOneItem() async throws {
        try await checkPersistedEntry(isPaid: false)
    }

    func testBlankDescriptionRejectsEntryWithoutSaving() async throws {
        do {
            _ = try await create(description: " \n\t ")
            XCTFail("Expected invalidDescription")
        } catch ValidationError.invalidDescription {}
        try checkEmptyStore()
    }

    func testNegativeAmountRejectsEntryWithoutSaving() async throws {
        do {
            _ = try await create(amount: -1)
            XCTFail("Expected invalidAmount")
        } catch ValidationError.invalidAmount {}
        try checkEmptyStore()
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
            categoryId: category.id,
            paymentMethodId: paymentMethod.id,
            groupId: group.id,
            isPaid: isPaid
        )
    }

    private func checkPersistedEntry(isPaid: Bool) async throws {
        let created = try await create(isPaid: isPaid)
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
