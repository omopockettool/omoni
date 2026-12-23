import XCTest
import SwiftData
@testable import Omoni

@MainActor
final class CreateRepositoryIntegrityTests: XCTestCase {
    private var swiftData: SwiftDataTestContainer!

    override func setUp() async throws {
        swiftData = try SwiftDataTestContainer()
    }

    override func tearDown() {
        swiftData = nil
    }

    func testCreateCategory_WithUnknownGroup_ThrowsNotFound() async {
        let repository = swiftData.makeCategoryRepository()

        do {
            _ = try await repository.createCategory(
                name: "Comida",
                color: "#FF0000",
                icon: "fork.knife",
                limit: nil,
                limitFrequency: "monthly",
                groupId: UUID()
            )
            XCTFail("Expected RepositoryError.notFound")
        } catch RepositoryError.notFound {
            // pass
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testCreatePaymentMethod_WithUnknownGroup_ThrowsNotFound() async {
        let repository = swiftData.makePaymentMethodRepository()

        do {
            _ = try await repository.createPaymentMethod(
                name: "Bizum",
                type: "digital",
                icon: "iphone",
                color: "#00FF00",
                isActive: true,
                groupId: UUID()
            )
            XCTFail("Expected RepositoryError.notFound")
        } catch RepositoryError.notFound {
            // pass
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testCreateItemList_WithUnknownCategory_ThrowsNotFound() async throws {
        let repository = swiftData.makeItemListRepository()
        let group = try swiftData.insertGroup()

        do {
            _ = try await repository.createItemList(
                description: "Compra",
                date: Date(),
                references: ItemListReferences(categoryId: UUID(), paymentMethodId: nil, groupId: group.id)
            )
            XCTFail("Expected RepositoryError.notFound")
        } catch RepositoryError.notFound {
            // pass
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testBothCreationsRejectCategoryFromAnotherGroup() async throws {
        let destination = try swiftData.insertGroup(name: "A")
        let other = try swiftData.insertGroup(name: "B")
        let category = try swiftData.insertCategory(name: "Comida", group: other)
        let method = try insertPaymentMethod(group: destination)

        try await assertBothCreationsReject(
            ItemListReferences(categoryId: category.id, paymentMethodId: method.id, groupId: destination.id)
        )
    }

    func testBothCreationsRejectPaymentMethodFromAnotherGroup() async throws {
        let destination = try swiftData.insertGroup(name: "A")
        let other = try swiftData.insertGroup(name: "B")
        let category = try swiftData.insertCategory(name: "Comida", group: destination)
        let method = try insertPaymentMethod(group: other)

        try await assertBothCreationsReject(
            ItemListReferences(categoryId: category.id, paymentMethodId: method.id, groupId: destination.id)
        )
    }

    func testBothCreationsAllowMatchingAndOmittedReferences() async throws {
        let group = try swiftData.insertGroup()
        let category = try swiftData.insertCategory(name: "Comida", group: group)
        let method = try insertPaymentMethod(group: group)

        for references in [
            ItemListReferences(categoryId: category.id, paymentMethodId: method.id, groupId: group.id),
            ItemListReferences(categoryId: category.id, paymentMethodId: nil, groupId: group.id),
            ItemListReferences(categoryId: nil, paymentMethodId: method.id, groupId: group.id),
            ItemListReferences(categoryId: nil, paymentMethodId: nil, groupId: group.id)
        ] {
            try await assertBothCreationsPersist(references)
        }
    }

    func testMissingGroupDoesNotBypassReferenceChecks() async throws {
        let group = try swiftData.insertGroup()
        let category = try swiftData.insertCategory(name: "Comida", group: group)
        let method = try insertPaymentMethod(group: group)

        try await assertBothCreationsReject(
            ItemListReferences(categoryId: category.id, paymentMethodId: nil, groupId: nil)
        )
        try await assertBothCreationsReject(
            ItemListReferences(categoryId: nil, paymentMethodId: method.id, groupId: nil)
        )
    }

    func testUngroupedReferencesOnlyMatchUngroupedCreations() async throws {
        let group = try swiftData.insertGroup()
        let category = SDCategory(name: "Comida")
        swiftData.context.insert(category)
        try swiftData.context.save()
        let method = try insertPaymentMethod(group: nil)

        try await assertBothCreationsReject(
            ItemListReferences(categoryId: category.id, paymentMethodId: nil, groupId: group.id)
        )
        try await assertBothCreationsReject(
            ItemListReferences(categoryId: nil, paymentMethodId: method.id, groupId: group.id)
        )
        try await assertBothCreationsPersist(
            ItemListReferences(categoryId: category.id, paymentMethodId: method.id, groupId: nil)
        )
        try await assertBothCreationsPersist(
            ItemListReferences(categoryId: nil, paymentMethodId: nil, groupId: nil)
        )
    }

    private func insertPaymentMethod(group: SDGroup?) throws -> SDPaymentMethod {
        let method = SDPaymentMethod(name: "Tarjeta")
        method.group = group
        swiftData.context.insert(method)
        try swiftData.context.save()
        return method
    }

    private func assertBothCreationsReject(_ references: ItemListReferences) async throws {
        let repository = swiftData.makeItemListRepository()
        do {
            _ = try await repository.createItemList(description: "Compra", date: Date(), references: references)
            XCTFail("Expected an out-of-scope reference to reject the empty list")
        } catch RepositoryError.notFound {}
        try assertNoEntries()

        do {
            _ = try await repository.createSingleEntry(
                description: "Café", amount: 2, date: Date(), references: references, isPaid: true
            )
            XCTFail("Expected an out-of-scope reference to reject the single entry")
        } catch RepositoryError.notFound {}
        try assertNoEntries()
    }

    private func assertNoEntries() throws {
        let reader = ModelContext(swiftData.container)
        XCTAssertEqual(try reader.fetchCount(FetchDescriptor<SDItemList>()), 0)
        XCTAssertEqual(try reader.fetchCount(FetchDescriptor<SDItem>()), 0)
    }

    private func assertBothCreationsPersist(_ references: ItemListReferences) async throws {
        let repository = swiftData.makeItemListRepository()
        let empty = try await repository.createItemList(description: "Compra", date: Date(), references: references)
        let single = try await repository.createSingleEntry(
            description: "Café", amount: 2, date: Date(), references: references, isPaid: true
        )
        let reader = ModelContext(swiftData.container)
        let saved = try reader.fetch(FetchDescriptor<SDItemList>())
        for entry in [empty, single] {
            let list = try XCTUnwrap(saved.first { $0.id == entry.id })
            XCTAssertEqual(list.group?.id, references.groupId)
            XCTAssertEqual(list.category?.id, references.categoryId)
            XCTAssertEqual(list.paymentMethod?.id, references.paymentMethodId)
            XCTAssertEqual(list.items.count, entry.id == empty.id ? 0 : 1)
        }
    }

    func testCreateItem_WithUnknownItemList_ThrowsNotFound() async {
        let repository = swiftData.makeItemRepository()

        do {
            _ = try await repository.createItem(
                description: "Cafe",
                amount: 2.5,
                quantity: 1,
                itemListId: UUID(),
                isPaid: false
            )
            XCTFail("Expected RepositoryError.notFound")
        } catch RepositoryError.notFound {
            // pass
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testCreateUserGroup_WithUnknownUser_ThrowsNotFound() async throws {
        let repository = swiftData.makeUserGroupRepository()
        let group = try swiftData.insertGroup()

        do {
            _ = try await repository.createUserGroup(userId: UUID(), groupId: group.id, role: "owner")
            XCTFail("Expected RepositoryError.notFound")
        } catch RepositoryError.notFound {
            // pass
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testCreateUserGroup_WithUnknownGroup_ThrowsNotFound() async throws {
        let repository = swiftData.makeUserGroupRepository()
        let user = try swiftData.insertUser()

        do {
            _ = try await repository.createUserGroup(userId: user.id, groupId: UUID(), role: "owner")
            XCTFail("Expected RepositoryError.notFound")
        } catch RepositoryError.notFound {
            // pass
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFailedCreate_DoesNotPersistPartialRecords() async throws {
        let categoryRepository = swiftData.makeCategoryRepository()

        do {
            _ = try await categoryRepository.createCategory(
                name: "Casa",
                color: "#FFFFFF",
                icon: "house.fill",
                limit: nil,
                limitFrequency: "monthly",
                groupId: UUID()
            )
            XCTFail("Expected RepositoryError.notFound")
        } catch RepositoryError.notFound {
            let stored = try swiftData.context.fetch(FetchDescriptor<SDCategory>())
            XCTAssertTrue(stored.isEmpty)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}
