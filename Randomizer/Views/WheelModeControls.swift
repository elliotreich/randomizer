import SwiftUI

struct WheelModeControls: View {
    @ObservedObject var store: RandomizerStore
    @Binding var showEditor: Bool
    @State private var newItem = ""
    @FocusState private var isNewItemFocused: Bool

    private var items: [String] {
        let list = store.selectedList
        return list?.items.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty } ?? []
    }

    private var winningIndex: Int? {
        guard !store.isRolling else { return nil }
        let headline = store.lastResult.headline
        guard !headline.isEmpty, headline != "—" else { return nil }
        // Only if lastResult came from wheel or lists and matches current list
        if store.lastResult.mode != .wheel && store.lastResult.mode != .lists { return nil }
        return items.firstIndex(of: headline)
    }

    var body: some View {
        VStack(spacing: 12) {
            // List selector (same as Lists mode, but compact)
            HStack(spacing: 8) {
                Menu {
                    ForEach(store.lists) { list in
                        Button {
                            store.selectedListID = list.id
                        } label: {
                            Label(list.name + " (\(list.items.count))", systemImage: list.icon)
                        }
                    }
                    Divider()
                    Button("Manage Lists…") { showEditor = true }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: store.selectedList?.icon ?? "chart.pie.fill")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 22, height: 22)
                            .background(Color.pink, in: RoundedRectangle(cornerRadius: 6))
                        VStack(alignment: .leading, spacing: 1) {
                            Text(store.selectedList?.name ?? "No list")
                                .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                                .foregroundStyle(.primary)
                            Text("\(items.count) slices")
                                .font(.system(size: 10.5, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Color.primary.opacity(0.07)))
                }
                .menuStyle(.borderlessButton)
                .frame(maxWidth: .infinity)

                Button { showEditor = true } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 12, weight: .semibold))
                        .frame(width: 32, height: 32)
                        .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
                .help("Edit lists")
            }

            // The wheel itself
            if items.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "chart.pie")
                        .font(.system(size: 28, weight: .light))
                        .foregroundStyle(.secondary)
                    Text("Add items to build your wheel")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                .frame(height: 220)
                .frame(maxWidth: .infinity)
                .background(Color.primary.opacity(0.03), in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.primary.opacity(0.06), style: StrokeStyle(lineWidth: 1, dash: [6,4])))
            } else {
                WheelView(items: items, isSpinning: store.isRolling, winningIndex: winningIndex) {
                    store.randomize()
                }
                .frame(width: 260, height: 260)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
            }

            // Quick add row (wrap chips below wheel too)
            if let list = store.selectedList {
                VStack(spacing: 8) {
                    FlowLayout(spacing: 6) {
                        ForEach(Array(list.items.enumerated()), id: \.offset) { idx, item in
                            Text(item)
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.pink.opacity(0.12), in: Capsule())
                                .overlay(Capsule().strokeBorder(Color.pink.opacity(0.18)))
                                .contextMenu {
                                    Button(role: .destructive) {
                                        if let li = store.lists.firstIndex(where: { $0.id == list.id }) {
                                            store.lists[li].items.remove(at: idx)
                                        }
                                    } label: { Label("Remove", systemImage: "trash") }
                                }
                        }
                    }

                    HStack(spacing: 8) {
                        TextField("Add slice…", text: $newItem)
                            .textFieldStyle(.roundedBorder)
                            .font(.system(size: 12))
                            .focused($isNewItemFocused)
                            .onSubmit { addItem() }
                        Button("Add") { addItem() }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                            .tint(.pink)
                            .disabled(newItem.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
                .padding(10)
                .background(Color.primary.opacity(0.03), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.primary.opacity(0.06)))
            }
        }
    }

    func addItem() {
        let trimmed = newItem.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if let idx = store.lists.firstIndex(where: { $0.id == store.selectedListID }) {
            store.lists[idx].items.append(trimmed)
            newItem = ""
        }
    }
}
