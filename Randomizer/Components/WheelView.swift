import SwiftUI

// MARK: - Wheel

struct WheelView: View {
    var items: [String]
    var isSpinning: Bool
    var winningIndex: Int?  // nil while spinning, set when settled
    var onTap: (() -> Void)? = nil

    // Internal rotation state (degrees, 0 = segment 0 at top)
    @State private var rotation: Double = 0
    @State private var lastWinning: Int? = nil

    // Palette — curated, not rainbow
    private let palette: [Color] = [
        Color(red: 1.00, green: 0.42, blue: 0.11), // orange
        Color(red: 0.23, green: 0.51, blue: 1.00), // blue
        Color(red: 0.59, green: 0.31, blue: 0.95), // purple
        Color(red: 0.89, green: 0.21, blue: 0.37), // pink-red
        Color(red: 0.00, green: 0.72, blue: 0.58), // teal
        Color(red: 0.30, green: 0.85, blue: 0.39), // green
        Color(red: 0.98, green: 0.75, blue: 0.09), // amber
        Color(red: 0.45, green: 0.65, blue: 0.99), // periwinkle
        Color(red: 1.00, green: 0.62, blue: 0.04), // gold
        Color(red: 0.20, green: 0.78, blue: 0.78), // cyan
        Color(red: 0.93, green: 0.33, blue: 0.93), // magenta
        Color(red: 0.50, green: 0.50, blue: 0.50), // gray fallback shifts hue
    ]

    private var count: Int { max(items.count, 1) }
    private var segmentAngle: Double { 360.0 / Double(count) }

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let radius = size / 2
            let center = CGPoint(x: geo.size.width/2, y: geo.size.height/2)

            ZStack {
                // Shadow base
                Circle()
                    .fill(Color.black.opacity(0.12))
                    .frame(width: size, height: size)
                    .blur(radius: 12)
                    .offset(y: 6)

                // Wheel
                ZStack {
                    ForEach(0..<count, id: \.self) { i in
                        WheelSlice(startAngle: .degrees(Double(i) * segmentAngle - 90),
                                   endAngle: .degrees(Double(i+1) * segmentAngle - 90))
                            .fill(palette[i % palette.count])
                            .overlay(
                                WheelSlice(startAngle: .degrees(Double(i) * segmentAngle - 90),
                                           endAngle: .degrees(Double(i+1) * segmentAngle - 90))
                                    .stroke(Color.white.opacity(0.22), lineWidth: 1.5)
                            )
                    }
                }
                .frame(width: size, height: size)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.85), lineWidth: 3))
                .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 3)
                .rotationEffect(.degrees(rotation))

                // Segment labels — placed at 62% radius, upright
                ForEach(0..<count, id: \.self) { i in
                    let angle = Double(i) * segmentAngle + segmentAngle/2 - 90 + rotation
                    let rad = angle * .pi / 180
                    let labelRadius = radius * 0.62
                    let x = center.x + cos(rad) * labelRadius
                    let y = center.y + sin(rad) * labelRadius
                    Text(items[i])
                        .font(.system(size: labelFontSize, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.35), radius: 1, x: 0, y: 1)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(width: labelWidth(for: size), alignment: .center)
                        .rotationEffect(.degrees(Self.uprightAngle(for: angle)))
                        .position(x: x, y: y)
                        .opacity(count > 12 ? (labelFontSize < 7 ? 0 : 1) : 1)
                }

                // Center cap
                ZStack {
                    Circle().fill(Color.white)
                        .frame(width: size * 0.28, height: size * 0.28)
                        .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 3)
                    Circle().fill(Color.primary.opacity(0.06))
                        .frame(width: size * 0.24, height: size * 0.24)
                    VStack(spacing: 1) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: size * 0.06, weight: .bold))
                            .foregroundStyle(Color.accentColor)
                        Text(isSpinning ? "SPINNING" : "SPIN")
                            .font(.system(size: size * 0.04, weight: .black, design: .rounded))
                            .tracking(0.6)
                            .foregroundStyle(.primary.opacity(0.75))
                    }
                }

                // Pointer at top — fixed, not rotating
                TrianglePointer()
                    .fill(Color.primary)
                    .frame(width: 22, height: 16)
                    .shadow(color: .black.opacity(0.18), radius: 3, x: 0, y: 2)
                    .position(x: center.x, y: 10)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .contentShape(Circle())
            .onTapGesture { onTap?() }
        }
        .onChange(of: isSpinning) { _, spinning in
            if spinning {
                // Kick a long spin — 5-6 full rotations plus a random offset
                let extra = Double.random(in: 1440...2040) // 4-5.6 turns
                let jitter = Double.random(in: -segmentAngle*0.35...segmentAngle*0.35)
                withAnimation(.timingCurve(0.16, 0.75, 0.25, 1, duration: 2.65)) {
                    rotation += extra + jitter
                }
            }
        }
        .onChange(of: winningIndex) { _, newIdx in
            guard let idx = newIdx, !isSpinning else { return }
            // Snap to winner after spin settles — align its center to pointer
            // Current pointer is at -90, so we need rotation = 90 - targetCenter — simplified to -idx*seg - seg/2
            // Wheel rotation moves the whole wheel. At rotation = 0, segment idx center is at angle = idx*seg + seg/2 -90.
            // To bring it to -90 (top), we need rotation = - (idx*seg + seg/2)
            // Because center + rotation = -90  => rotation = -90 - center0 = -idx*seg - seg/2
            let desired = -Double(idx) * segmentAngle - segmentAngle/2
            // Normalize to nearest equivalent that is ahead of current rotation (avoid backward snap)
            var delta = desired - rotation.truncatingRemainder(dividingBy: 360)
            // Wrap delta to [-180, 360)
            while delta < -90 { delta += 360 }
            let settleExtra = 720.0 // two extra turns for settle drama
            withAnimation(.timingCurve(0.2, 0.85, 0.25, 1, duration: 1.15)) {
                rotation += settleExtra + delta
            }
            lastWinning = idx
        }
        .onAppear {
            // If we already have a winner on appear, snap without animation
            if let idx = winningIndex {
                rotation = -Double(idx) * segmentAngle - segmentAngle/2
            }
        }
    }

    private var labelFontSize: CGFloat {
        switch count {
        case 1...4: return 12
        case 5...6: return 10.5
        case 7...8: return 9.5
        case 9...10: return 8.5
        case 11...14: return 7.5
        default: return 7
        }
    }
    // Opposite tangents share the same readable text orientation.
    nonisolated static func uprightAngle(for angle: Double) -> Double {
        let tangent = (angle + 90).truncatingRemainder(dividingBy: 360)
        let normalized = tangent < 0 ? tangent + 360 : tangent
        if normalized <= 90 { return normalized }
        if normalized < 270 { return normalized - 180 }
        return normalized - 360
    }

    private func labelWidth(for size: CGFloat) -> CGFloat {
        let circumference = .pi * size
        let arc = circumference / CGFloat(count)
        return min(arc * 0.85, size * 0.32)
    }
}

struct WheelSlice: Shape {
    var startAngle: Angle
    var endAngle: Angle
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        p.move(to: center)
        p.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        p.closeSubpath()
        return p
    }
}

struct TrianglePointer: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.closeSubpath()
        return p
    }
}
