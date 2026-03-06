import SwiftUI
import FocusNotchCore

// Panel shape: flat top (flush to screen edge), rounded convex corners at bottom.
struct NotchPanelShape: Shape {
    var bottomCornerRadius: CGFloat = 20

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let br = bottomCornerRadius

        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height - br))

        // Convex bottom-right
        path.addArc(
            center: CGPoint(x: rect.width - br, y: rect.height - br),
            radius: br, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false
        )

        path.addLine(to: CGPoint(x: br, y: rect.height))

        // Convex bottom-left
        path.addArc(
            center: CGPoint(x: br, y: rect.height - br),
            radius: br, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false
        )

        path.closeSubpath()
        return path
    }
}

private struct GalaxyBackgroundView: View {
    var body: some View {
        Image("GalaxyBackground")
            .resizable()
            .scaledToFill()
    }
}

struct NotchContentView: View {
    @Bindable var store: TaskStore
    var windowManager: NotchWindowManager

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private let panelShape = NotchPanelShape(bottomCornerRadius: 20)

    var body: some View {
        ZStack {
            if windowManager.isExpanded {
                expandedView
            } else {
                collapsedView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onReceive(timer) { _ in
            store.updateElapsedTime()
        }
    }

    // MARK: - Collapsed

    private var collapsedView: some View {
        Color.clear
    }

    // MARK: - Expanded

    private var expandedView: some View {
        VStack(spacing: 0) {
            // Space for the notch hardware
            Spacer()
                .frame(height: NSScreen.main?.safeAreaInsets.top ?? 38)

            VStack(spacing: 10) {
                // Active task
                if let active = store.activeTask {
                    ActiveTaskView(task: active, onPause: {
                        store.pause(id: active.id)
                    }, onComplete: {
                        store.complete(id: active.id)
                    })
                } else {
                    noActiveView
                }

                // Divider between active and paused
                if !store.pausedTasks.isEmpty {
                    Divider()
                        .background(Color.white.opacity(0.15))
                        .padding(.horizontal, 4)
                }

                // Paused tasks
                ForEach(store.pausedTasks) { task in
                    TaskRowView(task: task, onActivate: {
                        store.activate(id: task.id)
                    }, onDelete: {
                        store.delete(id: task.id)
                    })
                }

                // Add task
                if store.canAddTask {
                    if !store.tasks.isEmpty {
                        Divider()
                            .background(Color.white.opacity(0.15))
                            .padding(.horizontal, 4)
                    }

                    AddTaskView(onAdd: { title, context in
                        store.addTask(title: title, context: context)
                    })
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)

            Spacer(minLength: 0)
        }
        .background(GalaxyBackgroundView().clipShape(panelShape))
        .clipShape(panelShape)
    }

    private var noActiveView: some View {
        Text("No active task")
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(.white.opacity(0.5))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
    }
}
