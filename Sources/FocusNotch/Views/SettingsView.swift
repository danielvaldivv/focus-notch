import SwiftUI
import ServiceManagement

struct SettingsView: View {
    let updater: UpdaterManager

    var body: some View {
        TabView {
            GeneralSettingsTab()
                .tabItem { Label("General", systemImage: "gearshape") }

            UpdatesSettingsTab(updater: updater)
                .tabItem { Label("Updates", systemImage: "arrow.triangle.2.circlepath") }

            AboutTab()
                .tabItem { Label("About", systemImage: "info.circle") }
        }
        .frame(width: 420)
        .padding()
    }
}

// MARK: - General

private struct GeneralSettingsTab: View {
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @AppStorage(Preferences.collapseDelayKey) private var collapseDelay = Preferences.defaultCollapseDelay

    var body: some View {
        Form {
            Section("Behavior") {
                Toggle("Launch at login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, enabled in
                        do {
                            if enabled {
                                try SMAppService.mainApp.register()
                            } else {
                                try SMAppService.mainApp.unregister()
                            }
                        } catch {
                            // Registration may fail in debug builds without a signed bundle.
                            // It works correctly in notarized release builds.
                            launchAtLogin = SMAppService.mainApp.status == .enabled
                        }
                    }
            }

            Section("Panel") {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Collapse delay")
                        Spacer()
                        Text(String(format: "%.2f s", collapseDelay))
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                    Slider(value: $collapseDelay, in: 0.05...1.0, step: 0.05)
                }
            }

        }
        .formStyle(.grouped)
        .padding(.vertical, 8)
    }
}

// MARK: - Updates

private struct UpdatesSettingsTab: View {
    let updater: UpdaterManager

    var body: some View {
        Form {
            Section("Software Updates") {
                HStack {
                    Text("FocusNotch will check for updates automatically.")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Check Now") {
                        updater.checkForUpdates()
                    }
                    .disabled(!updater.canCheckForUpdates)
                }
            }
        }
        .formStyle(.grouped)
        .padding(.vertical, 8)
    }
}

// MARK: - About

private struct AboutTab: View {
    private let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    private let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "scope")
                .font(.system(size: 48))
                .foregroundStyle(.primary)

            VStack(spacing: 4) {
                Text("FocusNotch")
                    .font(.title2.bold())
                Text("Version \(version) (\(build))")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Text("A notch-native focus utility for macOS.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}
