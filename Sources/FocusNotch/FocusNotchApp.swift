import SwiftUI
import FocusNotchCore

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
        // Hide dock icon (equivalent to LSUIElement = YES)
        NSApplication.shared.setActivationPolicy(.accessory)

        let manager = NotchWindowManager()
        manager.setupPanel(store: store)
        self.windowManager = manager

    }
}
