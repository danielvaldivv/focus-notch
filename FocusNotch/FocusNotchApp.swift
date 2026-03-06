import SwiftUI
import UserNotifications

@main
struct FocusNotchApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        MenuBarExtra("FocusNotch", systemImage: "scope") {
            MenuBarContent(store: appDelegate.store, updater: appDelegate.updater)
        }

        Settings {
            SettingsView(updater: appDelegate.updater)
        }
    }
}

private struct MenuBarContent: View {
    @State var store: TaskStore
    let updater: UpdaterManager

    var body: some View {
        if let active = store.activeTask {
            Text(active.title)
                .font(.headline)
            Divider()
        } else if !store.tasks.isEmpty {
            Text("\(store.tasks.count) task\(store.tasks.count == 1 ? "" : "s") queued")
                .foregroundStyle(.secondary)
            Divider()
        }

        Button("Settings…") {
            NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
            NSApp.activate(ignoringOtherApps: true)
        }
        .keyboardShortcut(",")

        Button("Check for Updates…") {
            updater.checkForUpdates()
        }
        .disabled(!updater.canCheckForUpdates)

        Divider()

        Button("Quit FocusNotch") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    let store = TaskStore()
    let updater = UpdaterManager()
    var windowManager: NotchWindowManager?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApplication.shared.setActivationPolicy(.accessory)
        let manager = NotchWindowManager()
        manager.setupPanel(store: store)
        self.windowManager = manager
        windowManager?.showWelcome()
        sendWelcomeNotificationIfNeeded()
    }

    private func sendWelcomeNotificationIfNeeded() {
        let key = "hasLaunchedBefore"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        UserDefaults.standard.set(true, forKey: key)

        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = "FocusNotch is ready"
            content.body = "Hover over the notch to get started"
            content.sound = .default
            let request = UNNotificationRequest(
                identifier: "welcome",
                content: content,
                trigger: UNTimeIntervalNotificationTrigger(timeInterval: 3.0, repeats: false)
            )
            center.add(request)
        }
    }
}
