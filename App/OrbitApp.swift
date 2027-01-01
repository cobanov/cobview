import SwiftUI

@main
struct OrbitApp: App {
    @UIApplicationDelegateAdaptor private var delegate: AppDelegate
    @State private var library: Library = {
        #if DEBUG
        // Keep personal recents out of screenshots without changing the user's library.
        if ProcessInfo.processInfo.arguments.contains("-storeShots") {
            let root = URL.temporaryDirectory.appendingPathComponent("StoreShots", isDirectory: true)
            return Library(root: root, thumbnails: root.appendingPathComponent("Thumbnails", isDirectory: true))
        }
        #endif
        return Library()
    }()
    @State private var router = Router()
    @AppStorage("darkTheme") private var darkTheme = true

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(\.locale, Format.locale)
                .environment(library)
                .environment(router)
                // Light by default, dark as a choice in Settings; never the system's (the family's rule).
                .preferredColorScheme(darkTheme ? .dark : .light)
                .onOpenURL { url in router.open(url, into: library) }
                #if targetEnvironment(macCatalyst)
                .background(WindowSize())
                #endif
        }
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open…") { router.picking = true }
                    .keyboardShortcut("o")
            }
            CommandGroup(replacing: .appSettings) {
                Button("Settings…") { router.showSettings = true }
                    .keyboardShortcut(",")
            }
        }
    }
}

/// Replace the Mac’s standard Open command so models enter the CobView library.
final class AppDelegate: UIResponder, UIApplicationDelegate {
    override func buildMenu(with builder: any UIMenuBuilder) {
        super.buildMenu(with: builder)
        builder.remove(menu: .open)
    }
}

enum Platform {
    #if targetEnvironment(macCatalyst)
    static let isMac = true
    #else
    static let isMac = false
    #endif
}

#if targetEnvironment(macCatalyst)
/// Keeps the Mac window large enough for the model and both bars. `-windowSize 1440x900` (debug builds) sets the
/// window to an exact size, for App Store screenshots.
private struct WindowSize: UIViewRepresentable {
    func makeUIView(context: Context) -> Probe { Probe() }
    func updateUIView(_ uiView: Probe, context: Context) {}

    final class Probe: UIView {
        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard let scene = window?.windowScene else { return }
            scene.sizeRestrictions?.minimumSize = CGSize(width: 720, height: 600)
            #if DEBUG
            let arguments = ProcessInfo.processInfo.arguments
            if let i = arguments.firstIndex(of: "-windowSize"), i + 1 < arguments.count {
                let parts = arguments[i + 1].split(separator: "x").compactMap { Double($0) }
                if parts.count == 2 {
                    let frame = CGRect(x: 80, y: 80, width: parts[0], height: parts[1])
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        scene.requestGeometryUpdate(.Mac(systemFrame: frame))
                    }
                }
            }
            #endif
        }
    }
}
#endif
