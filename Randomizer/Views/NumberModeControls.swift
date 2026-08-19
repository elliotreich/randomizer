import SwiftUI

struct NumberModeControls: View {
    @Binding var config: NumberConfig
    @State private var minText: String = ""
    @State private var maxText: String = ""

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("MIN").font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary).tracking(0.5)
                    TextField("Min", text: Binding(get: { String(config.min) }, set: { v in
                        if let i = Int(v) { config.min = i }
                    }))
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 13, design: .monospaced))
                    .frame(width: 80)
                }
                Image(systemName: "arrow.right").font(.system(size: 11, weight: .semibold)).foregroundStyle(.tertiary).padding(.top, 14)
                VStack(alignment: .leading, spacing: 4) {
                    Text("MAX").font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary).tracking(0.5)
                    TextField("Max", text: Binding(get: { String(config.max) }, set: { v in
                        if let i = Int(v) { config.max = i }
                    }))
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 13, design: .monospaced))
                    .frame(width: 80)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 4) {
                    Text("COUNT").font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary).tracking(0.5)
                    Stepper(value: $config.count, in: 1...20) {
                        Text("\(config.count)").font(.system(size: 13, weight: .semibold, design: .rounded)).monospacedDigit().frame(width: 24)
                    }
                }
            }

            HStack(spacing: 14) {
                Toggle(isOn: $config.allowDuplicates) {
                    Label("Allow duplicates", systemImage: "doc.on.doc")
                        .font(.system(size: 11.5, weight: .medium))
                }
                .toggleStyle(.checkbox)
                Toggle(isOn: $config.sorted) {
                    Label("Sorted", systemImage: "arrow.up.arrow.down")
                        .font(.system(size: 11.5, weight: .medium))
                }
                .toggleStyle(.checkbox)
                Spacer()
            }

            // Quick presets
            HStack(spacing: 6) {
                ForEach([("1–10", 1,10), ("1–100",1,100), ("0–1",0,1), ("1–6",1,6)], id: \.0) { label, a, b in
                    Button(label) { config.min = a; config.max = b; config.count = 1 }
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(config.min==a && config.max==b ? Color.accentColor : Color.primary.opacity(0.06), in: Capsule())
                        .foregroundStyle(config.min==a && config.max==b ? .white : .secondary)
                        .buttonStyle(.plain)
                }
                Spacer()
            }
        }
        .padding(12)
        .background(Color.primary.opacity(0.03), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.primary.opacity(0.06)))
    }
}
