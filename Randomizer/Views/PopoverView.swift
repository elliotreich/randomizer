import SwiftUI

struct PopoverView: View {
    @EnvironmentObject var store: RandomizerStore
    @Environment(\.openSettings) private var openSettings
    @State private var showListEditor = false

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider().opacity(0.08)
            modePicker
            Divider().opacity(0.08)
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 16) {
                    ResultCard(result: store.lastResult, displayOverride: store.isRolling ? store.rollDisplay : nil, isRolling: store.isRolling, mode: store.mode) {
                        copyResult()
                    }
                    .padding(.top, 16)

                    modeControls

                    RandomizeButton(isRolling: store.isRolling) {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            store.randomize()
                        }
                    }
                    .keyboardShortcut(.defaultAction)
                    .keyboardShortcut("r", modifiers: .command)

                    historySection
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
            footer
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .overlay(alignment: .topTrailing) {
            Rectangle().fill(
                LinearGradient(colors: [Color.white.opacity(0.5), .clear], startPoint: .top, endPoint: .bottom)
            ).frame(height: 1).opacity(0.6)
        }
        .sheet(isPresented: $showListEditor) {
            ListEditorSheet(store: store)
        }
    }

    var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.accentColor)
                    .frame(width: 32, height: 32)
                Image(systemName: "die.face.5.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text("Randomizer")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)
                Text(store.mode.shortDescription)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(.secondary)
                    .contentTransition(.identity)
            }
            Spacer()
            HStack(spacing: 6) {
                Button {
                    NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
                        .frame(width: 28, height: 28)
                        .background(Color.primary.opacity(0.06), in: Circle())
                }
                .buttonStyle(.plain)
                .help("Settings")

                Button {
                    NSApp.terminate(nil)
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 28, height: 28)
                        .background(Color.primary.opacity(0.06), in: Circle())
                }
                .buttonStyle(.plain)
                .help("Quit")
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
    }

    var modePicker: some View {
        ModePicker(selected: $store.mode)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
    }

    @ViewBuilder
    var modeControls: some View {
        Group {
            switch store.mode {
            case .wheel:
                WheelModeControls(store: store, showEditor: $showListEditor)
            case .lists:
                ListModeControls(store: store, showEditor: $showListEditor)
            case .numbers:
                NumberModeControls(config: $store.numberConfig)
            case .dice:
                DiceModeControls(config: $store.diceConfig)
            case .coin:
                CoinModeControls()
            }
        }
        .animation(.easeInOut(duration: 0.22), value: store.mode)
    }

    var historySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Recent")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.5)
                Spacer()
                if !store.history.isEmpty {
                    Button("Clear") { store.history.removeAll() }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                        .buttonStyle(.plain)
                }
            }
            if store.history.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 12))
                        .foregroundStyle(.tertiary)
                    Text("No picks yet — hit Randomize")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Color.primary.opacity(0.06)))
            } else {
                VStack(spacing: 6) {
                    ForEach(store.history.prefix(6)) { entry in
                        HStack(spacing: 10) {
                            ZStack {
                                Circle().fill(colorForMode(entry.mode).opacity(0.14)).frame(width: 28, height: 28)
                                Image(systemName: entry.mode.icon)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(colorForMode(entry.mode))
                            }
                            VStack(alignment: .leading, spacing: 1) {
                                Text(entry.title)
                                    .font(.system(size: 12.5, weight: .semibold))
                                    .lineLimit(1)
                                Text(entry.detail + " · " + entry.relativeString)
                                    .font(.system(size: 10.5))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            Button {
                                copyToPasteboard(entry.title)
                            } label: {
                                Image(systemName: "doc.on.doc")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                            .help("Copy")
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(Color.primary.opacity(0.03), in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Color.primary.opacity(0.05)))
                    }
                }
            }
        }
    }

    var footer: some View {
        HStack(spacing: 8) {
            Label("⌘R to randomize", systemImage: "keyboard")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.tertiary)
            Spacer()
            Text("Add to Desktop with Widgets")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)
            Image(systemName: "widget.small.badge.plus")
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.primary.opacity(0.03))
        .overlay(Rectangle().fill(Color.primary.opacity(0.06)).frame(height: 1), alignment: .top)
    }

    func copyResult() { copyToPasteboard(store.lastResult.headline) }
    func copyToPasteboard(_ s: String) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(s, forType: .string)
        NSSound(named: "Pop")?.play()
    }
    func colorForMode(_ m: RandomizerMode) -> Color {
        switch m {
        case .wheel: return .pink
        case .lists: return .orange
        case .numbers: return .blue
        case .dice: return .purple
        case .coin: return .teal
        }
    }
}

struct RandomizeButton: View {
    var isRolling: Bool
    var action: () -> Void
    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isRolling {
                    ProgressView().scaleEffect(0.7).tint(.white)
                } else {
                    Image(systemName: "shuffle")
                        .font(.system(size: 14, weight: .bold))
                }
                Text(isRolling ? "Rolling…" : "Randomize")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 38)
            .background(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(isRolling ? Color.gray : Color.accentColor)
                    .shadow(color: Color.accentColor.opacity(isRolling ? 0 : 0.35), radius: 10, x: 0, y: 4)
            )
            .scaleEffect(isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.7), value: isPressed)
        }
        .buttonStyle(.plain)
        .disabled(isRolling)
        .onLongPressGesture(minimumDuration: 0, pressing: { p in isPressed = p }, perform: {})
    }
}

struct ListEditorSheet: View {
    @ObservedObject var store: RandomizerStore
    @Environment(\.dismiss) var dismiss
    @State private var selectedID: UUID?

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Manage Lists").font(.system(size: 14, weight: .semibold, design: .rounded))
                Spacer()
                Button("Done") { dismiss() }.keyboardShortcut(.defaultAction)
            }
            .padding(16)
            Divider()
            HStack(spacing: 12) {
                List(selection: $selectedID) {
                    ForEach(store.lists) { list in
                        Label(list.name, systemImage: list.icon)
                            .tag(list.id as UUID?)
                    }
                }
                .frame(width: 180)
                .listStyle(.sidebar)

                VStack(alignment: .leading, spacing: 10) {
                    if let sel = store.lists.first(where: { $0.id == selectedID }) {
                        TextField("List name", text: Binding(get: { sel.name }, set: { new in
                            if let idx = store.lists.firstIndex(where: { $0.id == sel.id }) {
                                store.lists[idx].name = new
                            }
                        }))
                        .textFieldStyle(.roundedBorder)
                        TextEditor(text: Binding(get: {
                            store.lists.first(where: { $0.id == sel.id })?.items.joined(separator: "\n") ?? ""
                        }, set: { new in
                            if let idx = store.lists.firstIndex(where: { $0.id == sel.id }) {
                                store.lists[idx].items = new.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
                            }
                        }))
                        .font(.system(size: 12, design: .monospaced))
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.primary.opacity(0.08)))
                        .frame(height: 220)
                        HStack {
                            Button("Duplicate") {
                                if let idx = store.lists.firstIndex(where: { $0.id == sel.id }) {
                                    var copy = store.lists[idx]
                                    copy.id = UUID()
                                    copy.name += " Copy"
                                    store.lists.insert(copy, at: idx + 1)
                                }
                            }
                            Spacer()
                            Button(role: .destructive) {
                                store.lists.removeAll(where: { $0.id == sel.id })
                                selectedID = store.lists.first?.id
                            } label: { Text("Delete").foregroundStyle(.red) }
                        }
                    } else {
                        Text("Select a list").foregroundStyle(.secondary)
                    }
                    Spacer()
                    HStack {
                        Button("New List") {
                            let n = ListPreset(name: "New List", items: ["Item 1", "Item 2", "Item 3"])
                            store.lists.append(n)
                            selectedID = n.id
                        }
                        .buttonStyle(.borderedProminent)
                        Spacer()
                    }
                }
                .padding(12)
            }
            .frame(height: 360)
        }
        .frame(width: 560, height: 420)
        .onAppear { selectedID = store.selectedListID }
    }
}
