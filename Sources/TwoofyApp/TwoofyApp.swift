#if os(macOS)
  import AppKit

  @main
  enum TwoofyApp {
    @MainActor
    static func main() {
      RaidFontRegistrar.register()
      PerformanceMonitor.shared.start()
      let application = TwoofyApplication.shared as! TwoofyApplication
      let delegate = MacAppDelegate()
      application.delegate = delegate
      application.setActivationPolicy(.regular)
      application.run()
    }
  }
#else
  import SwiftUI

  @main
  struct TwoofyApp: App {
    @StateObject private var model = AppModel()

    init() {
      RaidFontRegistrar.register()
      PerformanceMonitor.shared.start()
    }

    var body: some Scene {
      WindowGroup {
        RootView()
          .environmentObject(model)
          .preferredColorScheme(.dark)
      }
    }
  }
#endif
