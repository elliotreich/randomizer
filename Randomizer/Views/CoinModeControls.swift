import SwiftUI

struct CoinModeControls: View {
    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(Color.teal.opacity(0.14)).frame(width: 44, height: 44)
                    Image(systemName: "centsign.circle.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(Color.teal)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Coin Flip")
                        .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                    Text("50 / 50 · Heads or Tails · Fair coin")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(spacing: 4) {
                    Text("STREAK").font(.system(size: 9, weight: .semibold)).foregroundStyle(.secondary).tracking(0.5)
                    Text("—").font(.system(size: 11, weight: .semibold, design: .rounded)).foregroundStyle(.secondary)
                }
            }
            .padding(10)
            .background(Color.teal.opacity(0.07), in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Color.teal.opacity(0.14)))

            Text("Tip: add a widget to your Desktop to flip without opening the menu bar.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(Color.primary.opacity(0.03), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.primary.opacity(0.06)))
    }
}
