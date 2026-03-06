import Foundation

enum TaskStatus: String, Codable {
    case active
    case paused
    case completed
}

struct FocusTask: Identifiable, Codable {
    let id: UUID
    var title: String
    var context: String
    var status: TaskStatus
    let createdAt: Date
    var elapsedSeconds: Int

    init(title: String, context: String = "") {
        self.id = UUID()
        self.title = title
        self.context = context
        self.status = .paused
        self.createdAt = Date()
        self.elapsedSeconds = 0
    }
}
