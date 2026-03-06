import Sparkle

@Observable
final class UpdaterManager: NSObject {
    private let controller: SPUStandardUpdaterController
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
