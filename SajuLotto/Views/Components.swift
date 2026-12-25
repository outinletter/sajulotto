import SwiftUI

struct Card<Content: View>: View {
    let title: String
    let systemImage: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .foregroundStyle(.tint)
                .accessibilityAddTraits(.isHeader)
            content
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel()
    }
}

struct LottoBall: View {
    let number: Int?

    private var color: Color {
        guard let number else { return Color(white: 0.45) }
        return switch number {
        case ...10: Color(red: 0.96, green: 0.68, blue: 0.10)
        case ...20: Color(red: 0.16, green: 0.48, blue: 0.95)
        case ...30: Color(red: 0.93, green: 0.24, blue: 0.40)
        case ...40: Color(red: 0.47, green: 0.42, blue: 0.68)
        default: Color(red: 0.13, green: 0.68, blue: 0.48)
        }
    }

    var body: some View {
        Sphere(color: color)
            .overlay {
                Text(number.map { String(format: "%02d", $0) } ?? "?")
                    .font(.system(.callout, design: .rounded, weight: .heavy))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.45), radius: 1.5, y: 1)
                    .contentTransition(.numericText())
            }
            .frame(maxWidth: 48)
    }
}

struct RadarChart: View {
    let distribution: [Element: Int]
    var progress: Double

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = Double(min(size.width, size.height)) / 2 - 30
            func point(_ index: Int, _ scale: Double) -> CGPoint {
                let angle = Double(index) / 5 * 2 * .pi - .pi / 2
                return CGPoint(x: center.x + cos(angle) * radius * scale, y: center.y + sin(angle) * radius * scale)
            }
            func polygon(_ scale: (Int) -> Double) -> Path {
                var path = Path()
                path.addLines((0..<5).map { point($0, scale($0)) })
                path.closeSubpath()
                return path
            }
            for step in 1...4 {
                context.stroke(polygon { _ in Double(step) / 4 }, with: .color(.secondary.opacity(0.25)))
            }
            let shape = polygon { index in
                let count = distribution[Element.allCases[index]] ?? 0
                return min(max(Double(count) * 12.5 + 10, 15), 100) / 100 * progress
            }
            context.fill(shape, with: .color(.accentColor.opacity(0.25)))
            context.stroke(shape, with: .color(.accentColor), lineWidth: 2)
            for element in Element.allCases {
                context.draw(Text("\(element.korean)(\(element.hanja))").font(.footnote.bold()),
                             at: point(element.rawValue, 1 + 20 / radius))
            }
        }
        .frame(height: 240)
        .accessibilityElement()
        .accessibilityLabel("오행 분포 그래프")
        .accessibilityValue(Element.allCases.map { "\($0.korean) \(distribution[$0] ?? 0)" }.joined(separator: ", "))
    }
}
