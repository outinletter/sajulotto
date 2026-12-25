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

    /// Workers AI 스트림 한 조각. 모델에 따라 두 형식 중 하나로 온다.
    private struct Chunk: Decodable {
        struct Choice: Decodable {
            struct Delta: Decodable { let content: String? }
            let delta: Delta?
        }
        let choices: [Choice]?
        let response: String?
    }

    static func analysis(for report: SajuReport,
                         onText: @MainActor @Sendable (String) -> Void) async throws -> String {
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

        var request = URLRequest(url: endpoint, timeoutInterval: 60)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = body

        let (bytes, response) = try await URLSession.shared.bytes(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        switch status {
        case 200: break
        case 429: throw AIError.rateLimited
        default: throw AIError.server(status)
        }
        var text = ""
        var finished = false
        for try await line in bytes.lines where line.hasPrefix("data: ") {
            let payload = line.dropFirst(6)
            if payload == "[DONE]" {
                finished = true
                break
            }
            guard let chunk = try? JSONDecoder().decode(Chunk.self, from: Data(payload.utf8)),
                  let piece = chunk.choices?.first?.delta?.content ?? chunk.response, !piece.isEmpty else { continue }
            text += piece
            await onText(text)
        }
        // 중간에 끊긴 글은 저장하지 않는다.
        guard finished, !text.isEmpty else { throw URLError(.networkConnectionLost) }
        if cache.count >= 20 { cache.removeAll() }
        cache[id] = text
        UserDefaults.standard.set(cache, forKey: cacheKey)
        return text
    }
}
