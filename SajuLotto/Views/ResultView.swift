import SwiftUI

private struct Insight: Decodable {
    let name, flow, wealth, secret: String

    static let all: [String: Insight] = {
        guard let url = Bundle.main.url(forResource: "insights", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let value = try? JSONDecoder().decode([String: Insight].self, from: data) else { return [:] }
        return value
    }()
}

private enum AIState {
    case loading
    case loaded(String)
    case failed(String)
}

struct ResultView: View {
    let report: SajuReport
    let usesAI: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.openURL) private var openURL
    @State private var revealed = 0
    @State private var chartProgress = 0.0
    @State private var ai = AIState.loading
    @State private var attempt = 0
    @State private var showsMailError = false

    private let setNames = ["A · 기운 보완형", "B · 기운 집중형", "C · 우주 동조형", "D · 천지 순항형", "E · 길성 수호형"]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                header
                numbers
                pillars
                Card(title: "금주 오행 기운 하모니도", systemImage: "pentagon") {
                    RadarChart(distribution: report.distribution, progress: chartProgress)
                }
                insights
                if usesAI { analysis }
                Text("재미로 보는 콘텐츠이며 당첨이나 재정적 결과를 보장하지 않습니다.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("행운 보고서")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ShareLink(item: shareText)
        }
        .task { await reveal() }
        .task(id: attempt) { await loadAI() }
        .sensoryFeedback(.success, trigger: revealed) { _, new in new == 30 }
        .alert("메일 앱을 열 수 없습니다", isPresented: $showsMailError) {
            Button("확인", role: .cancel) {}
        } message: {
            Text("outinletter@daum.net 으로 신고 내용을 보내 주세요.")
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("\(report.input.name)님의 행운 보고서")
                .font(.system(.title2, design: .serif, weight: .bold))
            Text("금주 최고의 행운일")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("\(report.luckyWeekday) (\(report.luckyDateString))")
                .font(.title3.bold())
                .foregroundStyle(.tint)
        }
        .multilineTextAlignment(.center)
        .padding(.vertical, 8)
    }

    private var numbers: some View {
        Card(title: "\(report.luckyWeekday) 행운의 조합", systemImage: "sparkles") {
            ForEach(Array(report.numberSets.enumerated()), id: \.offset) { row, set in
                VStack(alignment: .leading, spacing: 8) {
                    Text(setNames[row])
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    HStack(spacing: 6) {
                        ForEach(Array(set.enumerated()), id: \.offset) { column, number in
                            let visible = row * 6 + column < revealed
                            LottoBall(number: visible ? number : nil)
                                .scaleEffect(visible || reduceMotion ? 1 : 0.85)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("조합 \(setNames[row])")
                .accessibilityValue(set.map(String.init).joined(separator: ", "))
            }
        }
    }

    private var pillars: some View {
        Card(title: "사주 명식 & 오행 분포", systemImage: "square.grid.4x3.fill") {
            HStack(alignment: .top) {
                ForEach(Array(zip(["년주", "월주", "일주", "시주"], report.pillars)), id: \.0) { title, pillar in
                    VStack(spacing: 6) {
                        Text(title).font(.caption).foregroundStyle(.secondary)
                        Text("\(pillar.stem)\n\(pillar.branch)")
                            .font(.system(.largeTitle, design: .serif, weight: .bold))
                        Text(pillar.stemKorean + pillar.branchKorean)
                            .font(.caption.bold())
                            .foregroundStyle(.tint)
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .combine)
                }
            }
            Divider()
            HStack {
                ForEach(Element.allCases, id: \.self) { element in
                    VStack(spacing: 4) {
                        Text(element.hanja).font(.headline)
                        Text("\(report.distribution[element] ?? 0)").font(.title3.bold()).foregroundStyle(.tint)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(element.korean) \(report.distribution[element] ?? 0)")
                }
            }
        }
    }

    @ViewBuilder
    private var insights: some View {
        if let insight = Insight.all[report.tenGod] {
            Card(title: "행운 요일의 기류", systemImage: "book") {
                Text(insight.name).font(.subheadline.bold())
                Text(insight.flow)
                Text("이번 주 7일 중 **\(report.luckyWeekday)**은 \(report.input.name)님의 일간과 **\(report.tenGod)**의 합을 이루는 날입니다. 일지와의 관계는 **\(report.relation.type)**(\(report.relation.label))입니다.")
            }
            Card(title: "재물운 포인트", systemImage: "wonsign.circle") {
                Text(insight.wealth)
            }
            Card(title: "행운을 부르는 비결", systemImage: "leaf") {
                Text(insight.secret)
            }
        }
    }

    private var analysis: some View {
        Card(title: "AI 심층 분석", systemImage: "wand.and.stars") {
            switch ai {
            case .loading:
                HStack(spacing: 10) {
                    ProgressView()
                    Text("AI가 사주를 분석하는 중입니다…").foregroundStyle(.secondary)
                }
            case .loaded(let text):
                MarkdownText(text: text)
                Button("부적절한 AI 결과 신고", systemImage: "exclamationmark.bubble", action: reportContent)
                    .font(.footnote)
                    .frame(minHeight: 44)
            case .failed(let message):
                Text(message).foregroundStyle(.secondary)
                Button("다시 시도", systemImage: "arrow.clockwise") { attempt += 1 }
                    .buttonStyle(.bordered)
                    .frame(minHeight: 44)
            }
        }
    }

    private var shareText: String {
        let lines = report.numberSets.enumerated().map { index, set in
            "\(setNames[index]): \(set.map(String.init).joined(separator: ", "))"
        }
        return (["\(report.luckyWeekday)(\(report.luckyDateString)) 행운의 번호"] + lines).joined(separator: "\n")
    }

    private func reveal() async {
        if reduceMotion {
            chartProgress = 1
            revealed = 30
            return
        }
        withAnimation(.smooth(duration: 0.5)) { chartProgress = 1 }
        while revealed < 30 {
            try? await Task.sleep(for: .milliseconds(70))
            if Task.isCancelled { return }
            withAnimation(.snappy(duration: 0.25)) { revealed += 1 }
        }
    }

    private func loadAI() async {
        guard usesAI else { return }
        ai = .loading
        do {
            let text = try await AIService.analysis(for: report)
            withAnimation(.smooth) { ai = .loaded(text) }
        } catch is CancellationError {
        } catch let error as URLError {
            if error.code != .cancelled { ai = .failed("네트워크에 연결할 수 없습니다. 연결 상태를 확인해 주세요.") }
        } catch {
            ai = .failed(error.localizedDescription)
        }
    }

    private func reportContent() {
        var components = URLComponents(string: "mailto:outinletter@daum.net")!
        components.queryItems = [
            URLQueryItem(name: "subject", value: "[SajuLotto] AI 생성 결과 신고"),
            URLQueryItem(name: "body", value: "문제가 된 AI 결과와 신고 사유를 적어주세요.\n\n신고 내용:"),
        ]
        openURL(components.url!) { accepted in
            if !accepted { showsMailError = true }
        }
    }
}
