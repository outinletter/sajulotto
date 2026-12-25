import Foundation

enum AIError: LocalizedError {
    case notConfigured
    case server(Int)
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .notConfigured: "AI 서버 주소가 설정되지 않은 빌드입니다."
        case .server(let code): "AI 서버가 요청을 처리하지 못했습니다(\(code)). 잠시 후 다시 시도해 주세요."
        case .invalidResponse: "AI 응답을 읽지 못했습니다. 잠시 후 다시 시도해 주세요."
        }
    }
}

struct AIService {
    private static let cachePrefix = "AI_SAJU_"

    private struct Reply: Decodable {
        struct Choice: Decodable {
            struct Message: Decodable { let content: String }
            let message: Message
        }
        let choices: [Choice]
    }

    static func analysis(for report: SajuReport) async throws -> String {
        let input = report.input
        let key = cachePrefix + "\(input.name)_\(input.year)-\(input.month)-\(input.day)_\(input.hourSlot ?? -1)_\(report.luckyDateString)"
        if let cached = UserDefaults.standard.string(forKey: key) { return cached }

        guard let string = Bundle.main.object(forInfoDictionaryKey: "WorkerURL") as? String,
              let url = URL(string: string), url.scheme == "https" else { throw AIError.notConfigured }

        var request = URLRequest(url: url, timeoutInterval: 90)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(["prompt": prompt(for: report)])

        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard status == 200 else { throw AIError.server(status) }
        guard let text = try? JSONDecoder().decode(Reply.self, from: data).choices.first?.message.content else {
            throw AIError.invalidResponse
        }
        UserDefaults.standard.set(text, forKey: key)
        return text
    }

    static func clearCache() {
        let defaults = UserDefaults.standard
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix(cachePrefix) {
            defaults.removeObject(forKey: key)
        }
    }

    private static func prompt(for report: SajuReport) -> String {
        let p = report.pillars.map { $0.stem + $0.branch }
        let d = report.distribution
        let day = report.luckyWeekday
        return """
        당신은 대한민국 최고의 사주 명리학 전문가이자, 지친 영혼을 달래주는 따뜻한 인생 상담가입니다. 아래 사주 정보를 바탕으로 행운일인 [\(day)]에 대해 마음의 위로와 동기부여가 되는 상세한 상담을 제공해주세요.

        [분석 대상 정보]
        - 이름: \(report.input.name)
        - 사주팔자(四柱): [년:\(p[0])] [월:\(p[1])] [일:\(p[2])] [시:\(p[3])]
        - 오행분포: 목[\(d[.wood]!)], 화[\(d[.fire]!)], 토[\(d[.earth]!)], 금[\(d[.metal]!)], 수[\(d[.water]!)]
        - 금주 행운일: \(day) (\(report.luckyDateString))
        - 십성(十星): \(report.tenGod)
        - 지지관계: \(report.relation.type) (\(report.relation.label))

        [출력 규칙 - 반드시 준수]
        1. **따뜻하고 공감적인 상담가 어조**를 사용하십시오. 사용자의 지친 마음(고민, 피로)을 먼저 어루만져주고 위로와 용기를 주는 내용을 핵심으로 합니다.
        2. 모든 한자는 예외 없이 '한글(한자)' 형식으로 표기하십시오. (예: 경(庚), 자(子))
        3. 마크다운(Markdown) 형식을 사용하여 제목, 강조 등을 섞어 읽기 편하게 작성하십시오.
        4. 분량은 약 800~1000자 내외로, 문장은 완결성 있게 마무리하십시오.

        [요청 사항]
        다음 항목을 포함하십시오.
        1. **당신을 위한 마음의 위로**: 사주에 나타난 기운을 통해 사용자의 고뇌와 피로를 공감하고 따뜻한 위로 건네기
        2. **다시 일어설 동기부여**: 타고난 기질과 이번 주 행운일(\(day))의 기운이 사용자에게 주는 긍정적인 메시지
        3. **재물운과 삶의 여유**: 재물운의 흐름을 설명하되, 삶의 여유를 찾는 조언과 추천 숫자 기운
        4. **마음을 밝히는 비책**: 행운의 색상, 방향과 더불어 지친 심신을 달랠 수 있는 구체적인 행동(명상, 산책 등) 제안

        사용자가 이 글을 읽고 다시 힘을 얻을 수 있도록 진심을 담아 작성해주세요.
        """
    }
}
