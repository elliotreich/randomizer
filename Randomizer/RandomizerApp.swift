import SwiftUI
import AppKit

@main
struct RandomizerApp: App {
    @StateObject private var store = RandomizerStore()
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        MenuBarExtra("Randomizer", systemImage: "die.face.5.fill") {
            PopoverView()
                .environmentObject(store)
                .frame(width: 386, height: 580)
                .fixedSize()
        }
        .menuBarExtraStyle(.window)

        Window("Randomizer", id: "main") {
            PopoverView()
                .environmentObject(store)
                .frame(width: 400, height: 640)
        }
        .windowResizability(.contentSize)
        .windowStyle(.titleBar)
        .defaultPosition(.center)
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("About Randomizer") { NSApplication.shared.orderFrontStandardAboutPanel(options: [:]) }
            }
            CommandGroup(after: .appInfo) {
                Button("Open Randomizer Window") {
                    NSApp.activate(ignoringOtherApps: true)
                    NSApp.windows.first(where: { $0.title == "Randomizer" })?.makeKeyAndOrderFront(nil)
                }
                .keyboardShortcut("o", modifiers: [.command])
                Divider()
                Button("Quit Randomizer") { NSApplication.shared.terminate(nil) }
                    .keyboardShortcut("q", modifiers: [.command])
            }
        }

        Settings {
            SettingsView()
                .environmentObject(store)
                .frame(width: 560, height: 480)
        }
    }
}

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    var mainWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            self.showMainWindow()
        }
    }

    @MainActor
    func showMainWindow() {
        if let existing = NSApp.windows.first(where: { $0.title == "Randomizer" && $0.isVisible }) {
            existing.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }
        let store = RandomizerStore()
        let content = PopoverView().environmentObject(store)
            .frame(width: 400, height: 640)
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 640),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Randomizer"
        window.center()
        window.contentView = NSHostingView(rootView: content)
        window.isReleasedWhenClosed = false
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        self.mainWindow = window
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag { Task { @MainActor in self.showMainWindow() } }
        return true
    }
}
