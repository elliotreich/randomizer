import SwiftUI

struct ListModeControls: View {
    @ObservedObject var store: RandomizerStore
    @Binding var showEditor: Bool
    @State private var newItem = ""
    @FocusState private var isNewItemFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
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
                    Button("New List…") {
                        let l = ListPreset(name: "Untitled", items: ["Option A", "Option B"])
                        store.lists.append(l)
                        store.selectedListID = l.id
                        showEditor = true
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: store.selectedList?.icon ?? "list.bullet")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 22, height: 22)
                            .background(Color.orange, in: RoundedRectangle(cornerRadius: 6))
                        VStack(alignment: .leading, spacing: 1) {
                            Text(store.selectedList?.name ?? "No list")
                                .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                                .foregroundStyle(.primary)
                            Text("\(store.selectedList?.items.count ?? 0) items")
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

            if let list = store.selectedList {
                VStack(alignment: .leading, spacing: 8) {
                    // Wrap layout using flexible rows
                    FlowLayout(spacing: 6) {
                        ForEach(Array(list.items.enumerated()), id: \.offset) { idx, item in
                            Text(item)
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.orange.opacity(0.12), in: Capsule())
                                .overlay(Capsule().strokeBorder(Color.orange.opacity(0.18)))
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
                        TextField("Add item…", text: $newItem)
                            .textFieldStyle(.roundedBorder)
                            .font(.system(size: 12))
                            .focused($isNewItemFocused)
                            .onSubmit { addItem() }
                        Button("Add") { addItem() }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                            .disabled(newItem.trimmingCharacters(in: .whitespaces).isEmpty)
                        Button {
                            if let s = NSPasteboard.general.string(forType: .string) {
                                let parts = s.components(separatedBy: CharacterSet(charactersIn: "\n,")).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
                                guard !parts.isEmpty, let li = store.lists.firstIndex(where: { $0.id == list.id }) else { return }
                                store.lists[li].items.append(contentsOf: parts)
                            }
                        } label: {
                            Image(systemName: "doc.on.clipboard")
                        }
                        .help("Import from clipboard (comma or newline separated)")
                        .buttonStyle(.bordered)
                        .controlSize(.small)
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

// Simple flow layout for chips
struct FlowLayout: Layout {
    var spacing: CGFloat = 6
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 300
        var height: CGFloat = 0
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for sv in subviews {
            let size = sv.sizeThatFits(.unspecified)
            if x + size.width > width {
                y += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }
        height = y + rowHeight
        return CGSize(width: width, height: height)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let width = bounds.width
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for sv in subviews {
            let size = sv.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            sv.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }
    }
}
