import SwiftUI

struct SpecRadarView: View {
    let entries: [CompareEntry]

    private let axes = ["Power", "Efficiency", "Space", "Tech", "Value"]
    private let palette: [Color] = [
        Color.iosBlue,
        Color(hex: "#34D399"),
        Color(hex: "#F59E0B"),
        Color(hex: "#F43F5E"),
    ]

    var body: some View {
        VStack(spacing: 14) {
            Canvas { context, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let radius = min(size.width, size.height) * 0.36
                let count = axes.count

                // Concentric pentagonal grid rings
                for ring in 1...4 {
                    let r = radius * (CGFloat(ring) / 4.0)
                    var path = Path()
                    for i in 0..<count {
                        let angle = -Double.pi / 2 + Double(i) * (2 * Double.pi / Double(count))
                        let pt = CGPoint(x: center.x + cos(angle) * r, y: center.y + sin(angle) * r)
                        if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
                    }
                    path.closeSubpath()
                    context.stroke(path, with: .color(.white.opacity(0.1)), lineWidth: 0.8)
                }

                // Spokes
                for i in 0..<count {
                    let angle = -Double.pi / 2 + Double(i) * (2 * Double.pi / Double(count))
                    var spoke = Path()
                    spoke.move(to: center)
                    spoke.addLine(to: CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius))
                    context.stroke(spoke, with: .color(.white.opacity(0.08)), lineWidth: 0.7)
                }

                // Data polygons
                for (idx, entry) in entries.enumerated() {
                    let s = entry.trim.scores
                    let vals: [Double] = [
                        Double(s.power),
                        Double(s.efficiency),
                        Double(s.space),
                        Double(s.tech),
                        Double(s.value),
                    ]
                    var poly = Path()
                    for i in 0..<count {
                        let norm = max(0.15, min(1.0, vals[i] / 100.0))
                        let angle = -Double.pi / 2 + Double(i) * (2 * Double.pi / Double(count))
                        let pt = CGPoint(
                            x: center.x + cos(angle) * radius * norm,
                            y: center.y + sin(angle) * radius * norm
                        )
                        if i == 0 { poly.move(to: pt) } else { poly.addLine(to: pt) }
                    }
                    poly.closeSubpath()
                    let col = palette[idx % palette.count]
                    context.fill(poly, with: .color(col.opacity(0.18)))
                    context.stroke(poly, with: .color(col), lineWidth: 2.0)
                }
            }
            .frame(height: 210)
            .overlay {
                GeometryReader { geo in
                    let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
                    let labelR = min(geo.size.width, geo.size.height) * 0.455
                    ForEach(0..<axes.count, id: \.self) { i in
                        let angle = -Double.pi / 2 + Double(i) * (2 * Double.pi / Double(axes.count))
                        Text(axes[i])
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.65))
                            .position(
                                x: center.x + cos(angle) * labelR,
                                y: center.y + sin(angle) * labelR
                            )
                    }
                }
            }

            // Legend
            HStack(spacing: 14) {
                ForEach(Array(entries.enumerated()), id: \.element.id) { idx, entry in
                    HStack(spacing: 5) {
                        Circle()
                            .fill(palette[idx % palette.count])
                            .frame(width: 8, height: 8)
                        Text("\(entry.car.model) \(entry.trim.name)")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.white.opacity(0.75))
                            .lineLimit(1)
                    }
                }
            }
        }
    }
}
