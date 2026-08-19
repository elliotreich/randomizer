import SwiftUI

struct DiceModeControls: View {
    @Binding var config: DiceConfig

    let sidesOptions = [4,6,8,10,12,20,100]

    var body: some View {
        VStack(spacing: 12) {
            // Sides picker
            VStack(alignment: .leading, spacing: 6) {
                Text("DIE TYPE").font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary).tracking(0.5)
                HStack(spacing: 6) {
                    ForEach(sidesOptions, id: \.self) { s in
                        Button {
                            config.sides = s
                        } label: {
                            Text("D\(s)")
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .monospacedDigit()
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 7)
                                .background(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(config.sides == s ? Color.purple : Color.primary.opacity(0.06))
                                )
                                .foregroundStyle(config.sides == s ? .white : .primary)
                                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(config.sides == s ? Color.purple.opacity(0.2) : Color.primary.opacity(0.06)))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("COUNT").font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary).tracking(0.5)
                    Stepper(value: $config.count, in: 1...10) {
                        HStack(spacing: 4) {
                            Text("\(config.count)×").font(.system(size: 13, weight: .semibold, design: .rounded)).monospacedDigit()
                            Text("D\(config.sides)").font(.system(size: 11, weight: .medium)).foregroundStyle(.secondary)
                        }
                    }
                }
                Divider().frame(height: 32)
                VStack(alignment: .leading, spacing: 4) {
                    Text("MODIFIER").font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary).tracking(0.5)
                    Stepper(value: $config.modifier, in: -20...20, step: 1) {
                        Text(config.modifier == 0 ? "—" : (config.modifier > 0 ? "+\(config.modifier)" : "\(config.modifier)"))
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(config.modifier == 0 ? .secondary : .primary)
                    }
                }
                Spacer()
            }

            HStack(spacing: 6) {
                Image(systemName: "dice")
                    .font(.system(size: 11))
                    .foregroundStyle(.purple)
                Text(config.notation)
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                Text("· Tap Randomize to roll")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Spacer()
                // visual dice preview
                HStack(spacing: 4) {
                    ForEach(0..<min(config.count, 5), id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(Color.purple.opacity(0.12))
                            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(Color.purple.opacity(0.22)))
                            .frame(width: 22, height: 22)
                            .overlay(Text("\(Int.random(in: 1...config.sides))").font(.system(size: 10, weight: .bold, design: .rounded)).foregroundStyle(.purple).opacity(0.35))
                    }
                    if config.count > 5 { Text("+\(config.count-5)").font(.system(size: 10, weight: .medium)).foregroundStyle(.secondary) }
                }
            }
            .padding(8)
            .background(Color.purple.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
        }
        .padding(12)
        .background(Color.primary.opacity(0.03), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.primary.opacity(0.06)))
    }
}
