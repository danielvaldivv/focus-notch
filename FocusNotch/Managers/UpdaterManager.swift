import Sparkle

@Observable
final class UpdaterManager: NSObject {
    private var controller: SPUStandardUpdaterController?
    private(set) var canCheckForUpdates = false

    override init() {
        super.init()
        guard Bundle.main.bundleIdentifier != nil else { return }
        let c = SPUStandardUpdaterController(
            startingUpdater: false,
            updaterDelegate: nil,
            userDriverDelegate: nil
        )
        controller = c
        canCheckForUpdates = c.updater.canCheckForUpdates
    }

    func checkForUpdates() {
        controller?.checkForUpdates(nil)
    }
}
