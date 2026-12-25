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
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 20))
    }
}

struct LottoBall: View {
    let number: Int?

    private var color: Color {
        guard let number else { return .gray }
        return switch number {
        case ...10: .yellow
        case ...20: .blue
        case ...30: .red
        case ...40: .gray
        default: .green
        }
    }

    var body: some View {
        Circle()
            .fill(color.gradient)
            .overlay {
                Text(number.map { String(format: "%02d", $0) } ?? "?")
                    .font(.system(.callout, design: .rounded, weight: .bold))
                    .minimumScaleFactor(0.6)
                    .foregroundStyle(.white)
                    .shadow(radius: 1)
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

/// AI 응답의 제목·목록·강조만 처리하는 간단한 마크다운 표시
struct MarkdownText: View {
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(text.components(separatedBy: .newlines).enumerated()), id: \.offset) { _, raw in
                line(raw.trimmingCharacters(in: .whitespaces))
            }
        }
        .textSelection(.enabled)
    }

    @ViewBuilder
    private func line(_ line: String) -> some View {
        if line.isEmpty || line.allSatisfy({ $0 == "-" || $0 == "*" }) {
            EmptyView()
        } else if line.hasPrefix("#") {
            Text(inline(String(line.drop(while: { $0 == "#" || $0 == " " }))))
                .font(.headline)
                .foregroundStyle(.tint)
                .padding(.top, 6)
        } else if line.hasPrefix("- ") || line.hasPrefix("* ") {
            HStack(alignment: .firstTextBaseline) {
                Text("•")
                Text(inline(String(line.dropFirst(2))))
            }
        } else {
            Text(inline(line))
        }
    }

    private func inline(_ string: String) -> AttributedString {
        (try? AttributedString(markdown: string,
                               options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)))
            ?? AttributedString(string)
    }
}
