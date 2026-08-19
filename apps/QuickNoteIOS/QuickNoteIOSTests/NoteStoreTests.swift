import XCTest
@testable import QuickNoteIOS

final class NoteStoreTests: XCTestCase {
    private var defaults: UserDefaults!
    private var store: NoteStore!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: "QuickNoteIOSTests")!
        defaults.removePersistentDomain(forName: "QuickNoteIOSTests")
        store = NoteStore(defaults: defaults)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: "QuickNoteIOSTests")
        super.tearDown()
    }

    func testLoadReturnsEmptyByDefault() {
        XCTAssertEqual(store.load(), "")
    }

    func testSaveAndLoad() {
        store.save(text: "Hallo Welt")
        XCTAssertEqual(store.load(), "Hallo Welt")
    }

    func testClear() {
        store.save(text: "Test")
        store.clear()
        XCTAssertEqual(store.load(), "")
    }
}
