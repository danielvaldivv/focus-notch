import Sparkle

/// Thin wrapper around Sparkle's SPUStandardUpdaterController.
///
/// SUFeedURL must be set in the app's Info.plist (or via Xcode build settings) before
/// auto-updates work in a signed/notarized build. Set it to your appcast.xml URL.
@Observable
final class UpdaterManager: NSObject {
    private let controller: SPUStandardUpdaterController

    /// Becomes true once Sparkle has initialised and a feed URL is configured.
    private(set) var canCheckForUpdates = false

    override init() {
        controller = SPUStandardUpdaterController(
            startingUpdater: true,
            updaterDelegate: nil,
            userDriverDelegate: nil
        )
        super.init()
        canCheckForUpdates = controller.updater.canCheckForUpdates
    }

    func checkForUpdates() {
        controller.checkForUpdates(nil)
    }
}
