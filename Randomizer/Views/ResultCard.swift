import SwiftUI

struct ResultCard: View {
    var result: LastResult
    var displayOverride: String?
    var isRolling: Bool
    var mode: RandomizerMode
    var onCopy: () -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.primary.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(
                            LinearGradient(colors: [accent.opacity(0.35), accent.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing),
                            lineWidth: 1.2
                        )
                )
                .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 6)
                .shadow(color: accent.opacity(0.12), radius: 18, x: 0, y: 8)

            VStack(spacing: 8) {
                HStack(spacing: 6) {
                    Circle().fill(accent).frame(width: 6, height: 6)
                    Text(mode.rawValue.uppercased())
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .tracking(0.6)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button(action: onCopy) {
                        HStack(spacing: 4) {
                            Image(systemName: "doc.on.doc")
                                .font(.system(size: 11, weight: .medium))
                            Text("Copy")
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                        }
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.primary.opacity(0.06), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }

                Text(displayOverride ?? result.displayHeadline)
                    .font(.system(size: headlineSize, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(.primary)
                    .contentTransition(.numericText())
                    .blur(radius: isRolling ? 1.2 : 0)
                    .scaleEffect(isRolling ? 0.98 : 1)
                    .animation(.easeInOut(duration: 0.12), value: isRolling)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: displayOverride)
                    .frame(minHeight: 44)

                Text(result.subline.isEmpty ? "—" : result.subline)
                    .font(.system(size: 11.5, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)

                if result.headline == "—" || result.headline == "-" {
                    Text("No history yet — hit Randomize")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.tertiary)
                } else {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 9))
                        Text(RelativeDateTimeFormatter().localizedString(for: result.timestamp, relativeTo: Date()))
                            .font(.system(size: 10, weight: .medium))
                    }
                    .foregroundStyle(.tertiary)
                }
            }
            .padding(16)
        }
        .frame(height: 148)
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(LinearGradient(colors: [.white.opacity(0.22), .clear], startPoint: .top, endPoint: .center))
                .allowsHitTesting(false)
        )
    }

    var accent: Color {
        switch mode {
        case .wheel: return Color.pink
        case .lists: return Color.orange
        case .numbers: return Color.blue
        case .dice: return Color.purple
        case .coin: return Color.teal
        }
    }

    var headlineSize: CGFloat {
        let len = (displayOverride ?? result.headline).count
        if len > 30 { return 16 }
        if len > 18 { return 20 }
        if len > 10 { return 26 }
        return 30
    }
}
