import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: RandomizerStore

    var body: some View {
        TabView {
            GeneralSettings(store: store)
                .tabItem { Label("General", systemImage: "gearshape") }
            ListsSettings(store: store)
                .tabItem { Label("Lists", systemImage: "list.bullet") }
            AboutSettings()
                .tabItem { Label("About", systemImage: "info.circle") }
        }
        .padding(16)
        .frame(width: 520, height: 420)
    }
}

struct GeneralSettings: View {
    @ObservedObject var store: RandomizerStore
    @AppStorage("launchAtLogin") private var launchAtLogin = false
    @AppStorage("showInDock") private var showInDock = false
    @AppStorage("playSound") private var playSound = true
    @AppStorage("copyOnRandomize") private var copyOnRandomize = false

    var body: some View {
        Form {
            Section("Behavior") {
                Toggle("Launch at login", isOn: $launchAtLogin)
                Toggle("Play sound on randomize", isOn: $playSound)
                Toggle("Copy result to clipboard automatically", isOn: $copyOnRandomize)
                Toggle("Show in Dock (restart required)", isOn: $showInDock)
                    .help("When off, Randomizer lives only in the menu bar (LSUIElement).")
            }
            Section("Defaults") {
                Picker("Default mode", selection: $store.mode) {
                    ForEach(RandomizerMode.allCases) { m in Text(m.rawValue).tag(m) }
                }
                .pickerStyle(.segmented)
                HStack {
                    Text("History")
                    Spacer()
                    Text("\(store.history.count) entries")
                        .foregroundStyle(.secondary)
                    Button("Clear") { store.history.removeAll() }
                }
            }
            Section("Widget") {
                Text("Add a widget: Right-click Desktop → Edit Widgets → search “Randomizer”. The widget shows your last result and has a Randomize button. It updates via App Groups and the Shared Store.")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .formStyle(.grouped)
    }
}

struct ListsSettings: View {
    @ObservedObject var store: RandomizerStore
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Presets").font(.headline)
                Spacer()
                Button("Reset to defaults") {
                    store.lists = ListPreset.presets
                    store.selectedListID = store.lists.first?.id
                }
            }
            List {
                ForEach(store.lists) { list in
                    HStack {
                        Label(list.name, systemImage: list.icon)
                        Spacer()
                        Text("\(list.items.count) items").foregroundStyle(.secondary).font(.caption)
                    }
                }
                .onDelete { idx in store.lists.remove(atOffsets: idx) }
                .onMove { src, dest in store.lists.move(fromOffsets: src, toOffset: dest) }
            }
            .frame(height: 220)
            HStack {
                Button("Add List") {
                    store.lists.append(ListPreset(name: "New List \(store.lists.count+1)", items: ["A", "B", "C"]))
                }
                Spacer()
                Text("Lists sync to widgets via the shared store").font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}

struct AboutSettings: View {
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.accentColor).frame(width: 64, height: 64)
                Image(systemName: "dice.fill").font(.system(size: 30)).foregroundStyle(.white)
            }
            Text("Randomizer").font(.system(size: 18, weight: .bold, design: .rounded))
            Text("Menu bar • WidgetKit • SwiftUI").font(.system(size: 11, weight: .medium)).foregroundStyle(.secondary)
            Text("A crisp, fast randomizer for lists, numbers, dice, and coin flips. Built as a menu bar extra with WidgetKit widgets for macOS Sonoma+. Results are persisted via the shared store and reload widget timelines on every pick.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)
            Divider().padding(.vertical, 4)
            HStack(spacing: 6) {
                Image(systemName: "keyboard").font(.system(size: 10))
                Text("⌘R to randomize · Copy with one click · History is local-only")
                    .font(.system(size: 10, weight: .medium)).foregroundStyle(.tertiary)
            }
            Spacer()
        }
        .padding(.top, 12)
    }
}
