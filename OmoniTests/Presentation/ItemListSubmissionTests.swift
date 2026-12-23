import SwiftData
import XCTest
@testable import Omoni

@MainActor
final class ItemListSubmissionTests: XCTestCase {
    func testOverlappingTapsAndDismissalOnlySaveOnce() async throws {
        let store = try SwiftDataTestContainer()
        let group = try store.insertGroup()
        let form = ItemListSubmission()
        let repository = store.makeItemListRepository()
        var completions = 0
        let save: @MainActor () async -> SDItemList? = {
            try? await self.purchase(repository, group: group)
        }
        let first = try XCTUnwrap(form.start(save: save, onSaved: { _ in completions += 1 }))
        // A second tap can arrive before the first task even starts.
        XCTAssertTrue(form.isLocked)
        XCTAssertNil(form.start(save: save, onSaved: nil))
        await first.value
        XCTAssertEqual(completions, 1)
        XCTAssertNil(form.start(save: save, onSaved: nil))
        try checkCounts(store, lists: 1, items: 1)
    }

    func testEmptyListRejectsReentryDuringSave() async throws {
        let store = try SwiftDataTestContainer()
        let group = try store.insertGroup()
        let form = ItemListSubmission()
        let repository = store.makeItemListRepository()
        let save: @MainActor () async -> SDItemList? = {
            try? await repository.createItemList(
                description: "Compra",
                date: Date(),
                references: ItemListReferences(categoryId: nil, paymentMethodId: nil, groupId: group.id)
            )
        }
        let first = try XCTUnwrap(form.start(save: {
            await Task.yield()
            XCTAssertNil(form.start(save: save, onSaved: nil))
            return await save()
        }, onSaved: nil))
        await first.value
        try checkCounts(store, lists: 1, items: 0)
    }

    func testFailedSaveUnlocksTheSameFormForRetry() async throws {
        enum Failure: Error { case beforeSave }
        let store = try SwiftDataTestContainer()
        let group = try store.insertGroup()
        let form = ItemListSubmission()
        var attempts = 0
        let repository = DefaultItemListRepository(context: store.context, trace: EntryTrace { _, _ in }) {
            attempts += 1
            if attempts == 1 { throw Failure.beforeSave }
        }
        let save: @MainActor () async -> SDItemList? = {
            try? await self.purchase(repository, group: group)
        }
        let failed = try XCTUnwrap(form.start(save: save, onSaved: { _ in XCTFail("Unexpected success") }))
        await failed.value
        XCTAssertFalse(form.isLocked)
        try checkCounts(store, lists: 0, items: 0)

        let retry = try XCTUnwrap(form.start(save: save, onSaved: nil))
        await retry.value
        XCTAssertEqual(attempts, 2)
        try checkCounts(store, lists: 1, items: 1)
    }

    func testNewFormAcceptsAnIdenticalPurchase() async throws {
        let store = try SwiftDataTestContainer()
        let group = try store.insertGroup()
        let repository = store.makeItemListRepository()
        for _ in 0..<2 {
            let form = ItemListSubmission()
            let task = try XCTUnwrap(form.start(save: {
                try? await self.purchase(repository, group: group)
            }, onSaved: nil))
            await task.value
        }
        try checkCounts(store, lists: 2, items: 2)
    }

    private func purchase(_ repository: ItemListRepository, group: SDGroup) async throws -> SDItemList {
        try await repository.createSingleEntry(
            description: "Café",
            amount: 2.50,
            date: Date(timeIntervalSince1970: 1_700_000_000),
            references: ItemListReferences(categoryId: nil, paymentMethodId: nil, groupId: group.id),
            isPaid: true
        )
    }

    private func checkCounts(_ store: SwiftDataTestContainer, lists: Int, items: Int) throws {
        let reader = ModelContext(store.container)
        XCTAssertEqual(try reader.fetchCount(FetchDescriptor<SDItemList>()), lists)
        XCTAssertEqual(try reader.fetchCount(FetchDescriptor<SDItem>()), items)
    }
}
