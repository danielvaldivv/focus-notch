import Foundation

@Observable
public class TaskStore {
    public var tasks: [FocusTask] = []

    private let fileURL: URL

    /// Production init — persists to Application Support/FocusNotch/tasks.json
    public init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let folder = appSupport.appendingPathComponent("FocusNotch", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        self.fileURL = folder.appendingPathComponent("tasks.json")
        load()
    }

    /// Testable init — persists to a custom URL (use a temp file in tests)
    public init(fileURL: URL) {
        self.fileURL = fileURL
        load()
    }

    // MARK: - Computed

    public var activeTask: FocusTask? {
        tasks.first { $0.status == .active }
    }

    public var pausedTasks: [FocusTask] {
        tasks.filter { $0.status == .paused }
    }

    public var canAddTask: Bool {
        tasks.count < 5
    }

    // MARK: - Actions

    public func addTask(title: String, context: String = "") {
        guard canAddTask else { return }
        if let index = tasks.firstIndex(where: { $0.status == .active }) {
            tasks[index].status = .paused
        }
        var task = FocusTask(title: title, context: context)
        task.status = .active
        tasks.append(task)
        save()
    }

    public func activate(id: UUID) {
        if let index = tasks.firstIndex(where: { $0.status == .active }) {
            tasks[index].status = .paused
        }
        if let index = tasks.firstIndex(where: { $0.id == id }) {
            tasks[index].status = .active
        }
        save()
    }

    public func pause(id: UUID) {
        if let index = tasks.firstIndex(where: { $0.id == id }) {
            tasks[index].status = .paused
        }
        save()
    }

    public func complete(id: UUID) {
        tasks.removeAll { $0.id == id }
        save()
    }

    public func delete(id: UUID) {
        tasks.removeAll { $0.id == id }
        save()
    }

    public func updateElapsedTime() {
        if let index = tasks.firstIndex(where: { $0.status == .active }) {
            tasks[index].elapsedSeconds += 1
        }
    }

    // MARK: - Persistence

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(tasks) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let loaded = try? decoder.decode([FocusTask].self, from: data) else { return }
        self.tasks = loaded.filter { $0.status != .completed }
    }
}
