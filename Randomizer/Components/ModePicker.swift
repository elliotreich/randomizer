import SwiftUI

struct ModePicker: View {
    @Binding var selected: RandomizerMode

    var body: some View {
        HStack(spacing: 4) {
            ForEach(RandomizerMode.allCases) { mode in
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) {
                        selected = mode
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: mode.icon)
                            .font(.system(size: 12, weight: selected == mode ? .semibold : .regular))
                        Text(mode.rawValue)
                            .font(.system(size: 9.5, weight: selected == mode ? .semibold : .medium, design: .rounded))
                    }
                    .foregroundStyle(selected == mode ? Color.white : Color.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(selected == mode ? Color.accentColor : Color.primary.opacity(0.06))
                            .shadow(color: selected == mode ? Color.accentColor.opacity(0.28) : .clear, radius: 8, x: 0, y: 3)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(selected == mode ? Color.white.opacity(0.18) : Color.primary.opacity(0.06), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
