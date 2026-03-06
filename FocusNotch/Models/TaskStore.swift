import Foundation

@Observable
class TaskStore {
    var tasks: [FocusTask] = []

    private let fileURL: URL

    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let folder = appSupport.appendingPathComponent("FocusNotch", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        self.fileURL = folder.appendingPathComponent("tasks.json")
        load()
    }

    // MARK: - Computed

    var activeTask: FocusTask? {
        tasks.first { $0.status == .active }
    }

    var pausedTasks: [FocusTask] {
        tasks.filter { $0.status == .paused }
    }

    var canAddTask: Bool {
        tasks.count < 5
    }

    // MARK: - Actions

    func addTask(title: String, context: String = "") {
        guard canAddTask else { return }
        // Pause current active task
        if let index = tasks.firstIndex(where: { $0.status == .active }) {
            tasks[index].status = .paused
        }
        var task = FocusTask(title: title, context: context)
        task.status = .active
        tasks.append(task)
        save()
    }

    func activate(id: UUID) {
        // Pause current active task
        if let index = tasks.firstIndex(where: { $0.status == .active }) {
            tasks[index].status = .paused
        }
        // Activate the requested task
        if let index = tasks.firstIndex(where: { $0.id == id }) {
            tasks[index].status = .active
        }
        save()
    }

    func pause(id: UUID) {
        if let index = tasks.firstIndex(where: { $0.id == id }) {
            tasks[index].status = .paused
        }
        save()
    }

    func complete(id: UUID) {
        tasks.removeAll { $0.id == id }
        save()
    }

    func delete(id: UUID) {
        tasks.removeAll { $0.id == id }
        save()
    }

    func updateElapsedTime() {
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
        // Filter out completed tasks (safety)
        self.tasks = loaded.filter { $0.status != .completed }
    }
}
