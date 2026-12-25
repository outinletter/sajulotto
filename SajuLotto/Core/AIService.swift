import Foundation

enum AIError: LocalizedError {
    case rateLimited, server(Int)

    var errorDescription: String? {
        switch self {
        case .rateLimited: "요청이 많습니다. 1분 뒤 다시 시도해 주세요."
        case .server(let code): "AI 서버가 요청을 처리하지 못했습니다(\(code)). 잠시 후 다시 시도해 주세요."
        }
    }
}

/// 이름·생년월일은 보내지 않고 계산된 사주 값만 보낸다.
enum AIService {
    static let endpoint = URL(string: "https://sajulotto.outinletter.workers.dev/")!
    static let cacheKey = "aiCache"

    private struct Query: Encodable {
        let pillars: [String]
        let elements: [Int]
        let luckyDay, luckyDate, tenGod, relationType, relationLabel: String
    }

    private struct Reply: Decodable { let text: String }

    static func analysis(for report: SajuReport) async throws -> String {
        let query = Query(
            pillars: report.pillars.map { $0.stem + $0.branch },
            elements: Element.allCases.map { report.distribution[$0] ?? 0 },
            luckyDay: report.luckyWeekday,
            luckyDate: report.luckyDateString,
            tenGod: report.tenGod,
            relationType: report.relation.type,
            relationLabel: report.relation.label
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        let body = try encoder.encode(query)
        let id = String(decoding: body, as: UTF8.self)

        var cache = UserDefaults.standard.dictionary(forKey: cacheKey) as? [String: String] ?? [:]
        if let cached = cache[id] { return cached }

        var request = URLRequest(url: endpoint, timeoutInterval: 90)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = body

        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        switch status {
        case 200: break
        case 429: throw AIError.rateLimited
        default: throw AIError.server(status)
        }
        let text = try JSONDecoder().decode(Reply.self, from: data).text
        if cache.count >= 20 { cache.removeAll() }
        cache[id] = text
        UserDefaults.standard.set(cache, forKey: cacheKey)
        return text
    }
}
