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

struct ResultView: View {
    let report: SajuReport

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var revealed = 0
    @State private var chartProgress = 0.0
    @State private var readingDone = false
    @State private var numbersVisible = false
    @State private var isOpen = true

    private let setNames = ["A · 기운 보완형", "B · 기운 집중형", "C · 우주 동조형", "D · 천지 순항형", "E · 길성 수호형"]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                header
                AICard(report: report) {
                    withAnimation(reduceMotion ? nil : .smooth) { readingDone = true }
                }
                numbers
                    .onScrollVisibilityChange(threshold: 0.2) { numbersVisible = $0 }
                weeklyRule
                pillars
                Card(title: "금주 오행 기운 하모니도") {
                    RadarChart(distribution: report.distribution, progress: chartProgress)
                }
                insights
                Text("재미로 보는 콘텐츠이며 당첨이나 재정적 결과를 보장하지 않습니다.")
                    .font(.footnote)
                    .foregroundStyle(Paper.soft.opacity(0.65))
            }
            .padding(16)
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .background { PaperBackground() }
        .foregroundStyle(Paper.soft)
        .tint(Paper.accentText)
        .navigationTitle("행운 보고서")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if readingDone {
                ShareLink(item: shareText)
            }
        }
        .task {
            withAnimation(reduceMotion ? nil : .smooth(duration: 0.5)) { chartProgress = 1 }
        }
        .task {
            while !Task.isCancelled {
                withAnimation(reduceMotion ? nil : .smooth) { isOpen = SajuEngine.isOpen(luckyDate: report.luckyDate) }
                try? await Task.sleep(for: .seconds(15))
            }
        }
        // 풀이가 끝나고 번호 카드가 화면에 보일 때 생성 애니메이션을 시작한다.
        .task(id: readingDone && numbersVisible) {
            if readingDone && numbersVisible { await reveal() }
        }
        .sensoryFeedback(.success, trigger: revealed) { _, new in new == 30 }
    }

    private var koreanDate: Date.FormatStyle {
        var style = Date.FormatStyle.dateTime.month().day().locale(Locale(identifier: "ko_KR"))
        style.timeZone = SajuEngine.koreaTimeZone
        return style
    }

    private var header: some View {
        VStack(spacing: 8) {
            Text("✧ 천 기 누 설 ✧")
                .font(.system(.caption, design: .serif, weight: .bold))
                .foregroundStyle(Paper.accentText)
                .accessibilityLabel("천기누설")
            Text("\(report.input.name)님의 행운 보고서")
                .font(.system(.title2, design: .serif, weight: .black))
            Text("\(report.luckyWeekday) · \(report.luckyDate.formatted(koreanDate))")
                .font(.system(.subheadline, design: .serif, weight: .bold))
                .foregroundStyle(Paper.accentText)
                .padding(.horizontal, 16)
                .padding(.vertical, 7)
                .overlay { Capsule().strokeBorder(Paper.accent) }
                .accessibilityLabel("금주 최고의 행운일 \(report.luckyWeekday) \(report.luckyDateString)")
        }
        .multilineTextAlignment(.center)
        .padding(.vertical, 8)
    }

    private var numbers: some View {
        Card(title: "\(report.luckyWeekday) 행운의 조합") {
            if !isOpen {
                Label("마감된 번호입니다. 새 번호는 일요일 0시부터 만들 수 있습니다.", systemImage: "lock")
                    .font(.subheadline.bold())
                    .foregroundStyle(Paper.accentText)
                    .frame(maxWidth: .infinity)
                    .transition(.opacity)
            }
            if !readingDone {
                Label("AI 사주 풀이가 끝나면 번호를 생성합니다", systemImage: "hourglass")
                    .font(.subheadline)
                    .foregroundStyle(Paper.soft.opacity(0.65))
                    .frame(maxWidth: .infinity, minHeight: 80)
            } else {
                ForEach(Array(report.numberSets.enumerated()), id: \.offset) { row, set in
                    VStack(spacing: 10) {
                        Rectangle().fill(Paper.accent.opacity(0.3)).frame(height: 1)
                        Text(setNames[row])
                            .font(.caption.bold())
                            .foregroundStyle(Paper.soft.opacity(0.65))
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
    }

    private var weeklyRule: some View {
        Card(title: "번호는 이렇게 정해집니다") {
            VStack(alignment: .leading, spacing: 10) {
                Text("번호는 한국 시간으로 일요일 0시부터 토요일 오후 7시 35분(추첨 방송 1시간 전)까지가 이번 주 기간입니다. 마감 뒤에도 번호는 '마감' 표시와 함께 볼 수 있고, 새 번호는 일요일 0시부터 만들 수 있습니다.")
                Text("이번 주 7일의 일진(그날의 간지)을 내 일간·일지와 견주어 점수를 매깁니다. 십성, 지지관계, 부족한 오행을 채우는지를 더해 가장 높은 날이 행운일이며, 점수가 같으면 앞선 요일입니다. 그래서 행운일이 이미 지난 요일일 수 있습니다.")
                Text("번호는 생년월일과 태어난 시로 계산한 사주 여덟 글자, 행운일 날짜, 이름으로 만듭니다. 입력이 같으면 그 주에는 몇 번을 눌러도 같은 번호가 나오고, 다음 번호는 \(nextRefresh) 0시부터 만들어집니다.")
            }
            .font(.subheadline)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// 행운일이 속한 주의 다음 일요일
    private var nextRefresh: String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = SajuEngine.koreaTimeZone
        let weekday = calendar.component(.weekday, from: report.luckyDate)
        let next = calendar.date(byAdding: .day, value: 8 - weekday, to: report.luckyDate) ?? report.luckyDate
        return next.formatted(koreanDate.weekday(.wide))
    }

    private var pillars: some View {
        Card(title: "사주 명식 & 오행 분포") {
            HStack(alignment: .top) {
                ForEach(Array(zip(["년주", "월주", "일주", "시주"], report.pillars)), id: \.0) { title, pillar in
                    VStack(spacing: 6) {
                        Text(title).font(.caption).foregroundStyle(Paper.soft.opacity(0.65))
                        Text("\(pillar.stem)\n\(pillar.branch)")
                            .font(.system(.largeTitle, design: .serif, weight: .bold))
                        Text(pillar.stemKorean + pillar.branchKorean)
                            .font(.caption.bold())
                            .foregroundStyle(Paper.accentText)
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
                        Text("\(report.distribution[element] ?? 0)").font(.title3.bold()).foregroundStyle(Paper.accentText)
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
            Card(title: "행운 요일의 기류") {
                Text(insight.name).font(.subheadline.bold())
                Text(insight.flow)
                Text("이번 주 7일 중 **\(report.luckyWeekday)**은 \(report.input.name)님의 일간과 **\(report.tenGod)**의 합을 이루는 날입니다. 일지와의 관계는 **\(report.relation.type)**(\(report.relation.label))입니다.")
            }
            Card(title: "재물운 포인트") {
                Text(insight.wealth)
            }
            Card(title: "행운을 부르는 비결") {
                Text(insight.secret)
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
            revealed = 30
            return
        }
        while revealed < 30 {
            try? await Task.sleep(for: .milliseconds(70))
            if Task.isCancelled { return }
            withAnimation(.snappy(duration: 0.25)) { revealed += 1 }
        }
    }
}
