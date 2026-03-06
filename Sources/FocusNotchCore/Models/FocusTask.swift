import Foundation

public enum TaskStatus: String, Codable {
    case active
    case paused
    case completed
}

public struct FocusTask: Identifiable, Codable {
    public let id: UUID
    public var title: String
    public var context: String
    public var status: TaskStatus
    public let createdAt: Date
    public var elapsedSeconds: Int

    public init(title: String, context: String = "") {
        self.id = UUID()
        self.title = title
        self.context = context
        self.status = .paused
        self.createdAt = Date()
        self.elapsedSeconds = 0
    }
}
