import XCTest
@testable import FocusNotchCore

// NOTE: Run tests via Xcode or GitHub Actions (xcodebuild test).
// XCTest requires the full Xcode SDK — not available with Command Line Tools only.

final class TaskStoreTests: XCTestCase {
    var store: TaskStore!
    var testURL: URL!

    override func setUp() {
        super.setUp()
        testURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("focusnotch-test-\(UUID().uuidString).json")
        store = TaskStore(fileURL: testURL)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: testURL)
        super.tearDown()
    }

    // MARK: - addTask

    func testAddTaskCreatesActiveTask() {
        store.addTask(title: "Write tests")
        XCTAssertEqual(store.tasks.count, 1)
        XCTAssertEqual(store.tasks.first?.title, "Write tests")
        XCTAssertEqual(store.tasks.first?.status, .active)
    }

    func testAddTaskPausesCurrentActiveTask() {
        store.addTask(title: "Task 1")
        store.addTask(title: "Task 2")
        XCTAssertEqual(store.tasks.filter { $0.status == .active }.count, 1)
        XCTAssertEqual(store.activeTask?.title, "Task 2")
        XCTAssertEqual(store.pausedTasks.count, 1)
    }

    func testAddTaskWithContext() {
        store.addTask(title: "Fix bug", context: "GitHub issue #42")
        XCTAssertEqual(store.tasks.first?.context, "GitHub issue #42")
    }

    func testAddTaskRespectsLimit() {
        for i in 1...5 { store.addTask(title: "Task \(i)") }
        XCTAssertFalse(store.canAddTask)
        store.addTask(title: "Task 6")
        XCTAssertEqual(store.tasks.count, 5)
    }

    // MARK: - activate

    func testActivateTaskMakesItActive() {
        store.addTask(title: "Task 1")
        store.addTask(title: "Task 2")
        let firstID = store.pausedTasks.first!.id
        store.activate(id: firstID)
        XCTAssertEqual(store.activeTask?.id, firstID)
        XCTAssertEqual(store.tasks.filter { $0.status == .active }.count, 1)
    }

    // MARK: - pause

    func testPauseTaskChangesStatus() {
        store.addTask(title: "Task 1")
        let id = store.activeTask!.id
        store.pause(id: id)
        XCTAssertNil(store.activeTask)
        XCTAssertEqual(store.pausedTasks.count, 1)
    }

    // MARK: - complete & delete

    func testCompleteTaskRemovesIt() {
        store.addTask(title: "Task 1")
        store.complete(id: store.activeTask!.id)
        XCTAssertTrue(store.tasks.isEmpty)
    }

    func testDeleteTaskRemovesIt() {
        store.addTask(title: "Task 1")
        store.delete(id: store.activeTask!.id)
        XCTAssertTrue(store.tasks.isEmpty)
    }

    // MARK: - elapsed time

    func testUpdateElapsedTimeIncrementsActiveTask() {
        store.addTask(title: "Task 1")
        store.updateElapsedTime()
        store.updateElapsedTime()
        XCTAssertEqual(store.activeTask?.elapsedSeconds, 2)
    }

    func testUpdateElapsedTimeDoesNotIncrementPausedTask() {
        store.addTask(title: "Task 1")
        store.addTask(title: "Task 2")
        let task1ID = store.pausedTasks.first!.id
        store.updateElapsedTime()
        XCTAssertEqual(store.tasks.first { $0.id == task1ID }?.elapsedSeconds, 0)
    }

    // MARK: - canAddTask

    func testCanAddTaskIsTrueWhenBelowLimit() {
        XCTAssertTrue(store.canAddTask)
        store.addTask(title: "Task 1")
        XCTAssertTrue(store.canAddTask)
    }

    func testCanAddTaskIsFalseAtLimit() {
        for i in 1...5 { store.addTask(title: "Task \(i)") }
        XCTAssertFalse(store.canAddTask)
    }

    // MARK: - Persistence

    func testTasksPersistedAndReloaded() {
        store.addTask(title: "Persisted Task")
        let reloaded = TaskStore(fileURL: testURL)
        XCTAssertEqual(reloaded.tasks.count, 1)
        XCTAssertEqual(reloaded.tasks.first?.title, "Persisted Task")
    }

    func testCompletedTasksNotReloadedFromDisk() {
        store.addTask(title: "Task 1")
        store.complete(id: store.activeTask!.id)
        let reloaded = TaskStore(fileURL: testURL)
        XCTAssertTrue(reloaded.tasks.isEmpty)
    }
}
