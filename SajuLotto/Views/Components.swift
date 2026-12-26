import SwiftUI

struct Card<Content: View>: View {
    let title: String
    var info: (() -> Void)? = nil
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.system(.headline, design: .serif, weight: .bold))
                .foregroundStyle(Paper.accentText)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
                .overlay(alignment: .trailing) {
                    if let info {
                        Button("\(title) 안내", systemImage: "info.circle", action: info)
                            .labelStyle(.iconOnly)
                            .foregroundStyle(Paper.accentText)
                            .frame(width: 44, height: 44)
                            .contentShape(.rect)
                    }
                }
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white, in: .rect(cornerRadius: 18))
        .overlay { RoundedRectangle(cornerRadius: 18).strokeBorder(Paper.accent.opacity(0.35)) }
        .shadow(color: Paper.soft.opacity(0.05), radius: 10, y: 4)
    }
}

/// 금테를 두른 오방색 번호
struct LottoBall: View {
    let number: Int?

    private var color: Color {
        guard let number else { return Color(red: 0.76, green: 0.71, blue: 0.67) }
        return switch number {
        case ...10: Color(red: 0xB9 / 255, green: 0x86 / 255, blue: 0x3C / 255)
        case ...20: Color(red: 0x4F / 255, green: 0x72 / 255, blue: 0x96 / 255)
        case ...30: Color(red: 0xA9 / 255, green: 0x55 / 255, blue: 0x4A / 255)
        case ...40: Color(red: 0x6F / 255, green: 0x64 / 255, blue: 0x78 / 255)
        default: Color(red: 0x5E / 255, green: 0x7D / 255, blue: 0x5A / 255)
        }
    }

    var body: some View {
        Circle()
            .fill(color)
            .overlay { Circle().strokeBorder(Paper.accent, lineWidth: 1.5) }
            .padding(3)
            .overlay { Circle().strokeBorder(Paper.accent, lineWidth: 1.2) }
            .overlay {
                Text(number.map { String(format: "%02d", $0) } ?? "?")
                    .font(.system(.body, design: .serif, weight: .heavy))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .foregroundStyle(.white)
                    .padding(6)
                    .contentTransition(.numericText())
            }
            .aspectRatio(1, contentMode: .fit)
            .frame(maxWidth: 46)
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
            context.fill(shape, with: .color(Paper.accent.opacity(0.25)))
            context.stroke(shape, with: .color(Paper.accent), lineWidth: 2)
            for element in Element.allCases {
                context.draw(Text("\(element.korean)(\(element.hanja)) \(distribution[element] ?? 0)").font(.footnote.bold()),
                             at: point(element.rawValue, 1 + 20 / radius))
            }
        }
        .frame(height: 240)
        .accessibilityElement()
        .accessibilityLabel("오행 분포 그래프")
        .accessibilityValue(Element.allCases.map { "\($0.korean) \(distribution[$0] ?? 0)" }.joined(separator: ", "))
    }
}
