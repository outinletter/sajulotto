import Foundation

public enum Element: Int, CaseIterable, Sendable {
    case wood, fire, earth, metal, water
    public var hanja: String { ["木", "火", "土", "金", "水"][rawValue] }
    public var korean: String { ["목", "화", "토", "금", "수"][rawValue] }
}

public struct Pillar: Sendable, Equatable {
    public let stemIndex: Int?
    public let branchIndex: Int?

    public var stem: String { stemIndex.map { SajuEngine.stems[$0] } ?? "?" }
    public var branch: String { branchIndex.map { SajuEngine.branches[$0] } ?? "?" }
    public var stemKorean: String { stemIndex.map { SajuEngine.stemsKorean[$0] } ?? "시" }
    public var branchKorean: String { branchIndex.map { SajuEngine.branchesKorean[$0] } ?? "미상" }
}

public struct BranchRelation: Sendable, Equatable {
    public let type: String
    public let score: Int
    public let label: String
}

public struct SajuInput: Sendable, Equatable {
    public var name: String
    /// 양력 생년월일
    public var year: Int
    public var month: Int
    public var day: Int
    /// 시지(0 = 자시 … 11 = 해시). 모르면 nil
    public var hourSlot: Int?
    public var longitude: Double

    public init(name: String, year: Int, month: Int, day: Int, hourSlot: Int?, longitude: Double) {
        self.name = name
        self.year = year
        self.month = month
        self.day = day
        self.hourSlot = hourSlot
        self.longitude = longitude
    }
}

public struct SajuReport: Sendable, Equatable {
    public let input: SajuInput
    /// 년·월·일·시
    public let pillars: [Pillar]
    public let distribution: [Element: Int]
    public let luckyDate: Date
    public let luckyDateString: String
    public let luckyWeekday: String
    public let tenGod: String
    public let relation: BranchRelation
    public let numberSets: [[Int]]

    public var dayElement: Element { SajuEngine.element(ofStem: pillars[2].stemIndex ?? 4) }
}

public enum SajuEngine {
    static let stems = ["甲", "乙", "丙", "丁", "戊", "己", "庚", "辛", "壬", "癸"]
    static let branches = ["子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥"]
    static let stemsKorean = ["갑", "을", "병", "정", "무", "기", "경", "신", "임", "계"]
    static let branchesKorean = ["자", "축", "인", "묘", "진", "사", "오", "미", "신", "유", "술", "해"]
    public static let weekdayNames = ["일요일", "월요일", "화요일", "수요일", "목요일", "금요일", "토요일"]

    /// 주간 기준은 한국 시간
    public static let koreaTimeZone = TimeZone(identifier: "Asia/Seoul")!

    /// 번호는 일요일 0시부터 토요일 19시 35분(추첨 방송 20시 35분의 1시간 전)까지 볼 수 있다.
    /// `luckyDate` 가 `now` 와 다른 주이면 지난 번호다.
    public static func isOpen(luckyDate: Date, now: Date = .now) -> Bool {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = koreaTimeZone
        calendar.firstWeekday = 1
        guard calendar.isDate(luckyDate, equalTo: now, toGranularity: .weekOfYear) else { return false }
        let c = calendar.dateComponents([.weekday, .hour, .minute], from: now)
        return c.weekday != 7 || c.hour! * 60 + c.minute! < 19 * 60 + 35
    }

    static func element(ofStem index: Int) -> Element {
        Element(rawValue: index / 2) ?? .earth
    }

    static func element(ofBranch index: Int) -> Element {
        [.water, .earth, .wood, .wood, .earth, .fire, .fire, .earth, .metal, .metal, .earth, .water][index]
    }

    static func julianDayNumber(_ year: Int, _ month: Int, _ day: Int) -> Int {
        let a = (14 - month) / 12
        let y = year + 4800 - a
        let m = month + 12 * a - 3
        return day + (153 * m + 2) / 5 + 365 * y + y / 4 - y / 100 + y / 400 - 32045
    }

    static func dayPillar(_ year: Int, _ month: Int, _ day: Int) -> Pillar {
        let cycle = (julianDayNumber(year, month, day) + 49) % 60
        return Pillar(stemIndex: cycle % 10, branchIndex: cycle % 12)
    }

    static func relation(day: Int, target: Int) -> BranchRelation {
        let yukhap = [0: 1, 1: 0, 2: 11, 11: 2, 3: 10, 10: 3, 4: 9, 9: 4, 5: 8, 8: 5, 6: 7, 7: 6]
        let pa = [0: 9, 9: 0, 1: 4, 4: 1, 2: 11, 11: 2, 3: 6, 6: 3, 5: 8, 8: 5, 7: 10, 10: 7]
        let hae = [0: 7, 7: 0, 1: 6, 6: 1, 2: 5, 5: 2, 3: 4, 4: 3, 8: 11, 11: 8, 9: 10, 10: 9]
        let samhap = [[8, 0, 4], [11, 3, 7], [2, 6, 10], [5, 9, 1]]

        if day == target { return BranchRelation(type: "자형(自刑)", score: -8, label: "비화·중복") }
        if samhap.contains(where: { $0.contains(day) && $0.contains(target) }) {
            return BranchRelation(type: "삼합(三合)", score: 30, label: "강한 화합")
        }
        if yukhap[day] == target { return BranchRelation(type: "육합(六合)", score: 22, label: "조화") }
        if (day + 6) % 12 == target { return BranchRelation(type: "충(沖)", score: -22, label: "충돌·변동") }
        if pa[day] == target { return BranchRelation(type: "파(破)", score: -12, label: "파열") }
        if hae[day] == target { return BranchRelation(type: "해(害)", score: -12, label: "방해") }
        return BranchRelation(type: "평(平)", score: 0, label: "무난")
    }

    static func tenGod(day: Int, target: Int) -> String {
        let dayElement = day / 2
        let targetElement = target / 2
        let same = day % 2 == target % 2
        if dayElement == targetElement { return same ? "비견" : "겁재" }
        if (dayElement + 1) % 5 == targetElement { return same ? "식신" : "상관" }
        if (dayElement + 2) % 5 == targetElement { return same ? "편재" : "정재" }
        if (targetElement + 2) % 5 == dayElement { return same ? "편관" : "정관" }
        return same ? "편인" : "정인"
    }

    static func pillars(for input: SajuInput) -> [Pillar] {
        let offset = Int(((135 - input.longitude) * 4).rounded())
        var hour = 12
        var minute = 0
        var hourBranch: Int?
        if let slot = input.hourSlot {
            let total = (slot * 2 + 1) * 60 - offset
            hour = total / 60
            minute = total % 60
            let adjusted = (total + 1440) % 1440
            hourBranch = (adjusted >= 1380 || adjusted < 60) ? 0 : (adjusted + 60) / 120
        }
        let birth = SolarTerms.koreaDate(input.year, input.month, input.day, hour, minute)

        // 년주: 입춘 기준
        let effectiveYear = birth < SolarTerms.jeol(year: input.year, month: 2) ? input.year - 1 : input.year
        let yearCycle = ((effectiveYear - 4) % 60 + 60) % 60
        let yearPillar = Pillar(stemIndex: yearCycle % 10, branchIndex: yearCycle % 12)

        // 월주: 절입 시각 기준
        let before = birth < SolarTerms.jeol(year: input.year, month: input.month)
        let monthBranch = before ? (input.month - 1) % 12 : input.month % 12
        let tigerStem = [2, 4, 6, 8, 0][(yearCycle % 10) % 5]
        let monthPillar = Pillar(stemIndex: (tigerStem + (monthBranch + 10) % 12) % 10, branchIndex: monthBranch)

        let day = dayPillar(input.year, input.month, input.day)
        let hourPillar: Pillar
        if let hourBranch, let dayStem = day.stemIndex {
            hourPillar = Pillar(stemIndex: ((dayStem % 5) * 2 + hourBranch) % 10, branchIndex: hourBranch)
        } else {
            hourPillar = Pillar(stemIndex: nil, branchIndex: nil)
        }
        return [yearPillar, monthPillar, day, hourPillar]
    }

    public static func report(for input: SajuInput, today: Date = .now, timeZone: TimeZone = SajuEngine.koreaTimeZone) -> SajuReport {
        let pillars = pillars(for: input)
        var distribution = Dictionary(uniqueKeysWithValues: Element.allCases.map { ($0, 0) })
        for pillar in pillars {
            guard let stem = pillar.stemIndex, let branch = pillar.branchIndex else { continue }
            distribution[element(ofStem: stem), default: 0] += 1
            distribution[element(ofBranch: branch), default: 0] += 1
        }
        let weakest = Element.allCases
            .sorted { (distribution[$0]!, $0.rawValue) < (distribution[$1]!, $1.rawValue) }
            .prefix(2)

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let weekdayIndex = calendar.component(.weekday, from: today) - 1
        let dayStem = pillars[2].stemIndex!
        let dayBranch = pillars[2].branchIndex!

        var best: (score: Int, index: Int, date: Date, god: String, relation: BranchRelation)?
        for index in 0..<7 {
            let date = calendar.date(byAdding: .day, value: index - weekdayIndex, to: today)!
            let c = calendar.dateComponents([.year, .month, .day], from: date)
            let target = dayPillar(c.year!, c.month!, c.day!)
            let god = tenGod(day: dayStem, target: target.stemIndex!)
            let branchRelation = relation(day: dayBranch, target: target.branchIndex!)
            let bonus = ["편재": 25, "정재": 25, "식신": 18, "상관": 18, "편인": 10, "정인": 10,
                         "정관": 12, "편관": 5, "비견": 8, "겁재": 8]
            var score = 50 + (bonus[god] ?? 0) + branchRelation.score
            for e in [element(ofStem: target.stemIndex!), element(ofBranch: target.branchIndex!)] where weakest.contains(e) {
                score += 8
            }
            if score > (best?.score ?? -1) { best = (score, index, date, god, branchRelation) }
        }
        // 모든 점수는 0 이상이므로 항상 값이 있다
        let lucky = best!
        let c = calendar.dateComponents([.year, .month, .day], from: lucky.date)
        let dateString = String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
        let time = input.hourSlot.map(String.init) ?? "unknown"
        // 생년월일이 다르면 번호도 달라지도록 사주 여덟 글자를 함께 넣는다
        let chart = pillars.map { $0.stem + $0.branch }.joined()
        let seed = seed(input.name + dateString + time + chart)

        return SajuReport(
            input: input,
            pillars: pillars,
            distribution: distribution,
            luckyDate: lucky.date,
            luckyDateString: dateString,
            luckyWeekday: weekdayNames[lucky.index],
            tenGod: lucky.god,
            relation: lucky.relation,
            numberSets: [77, 88, 99, 111, 222].map { numbers(seed: seed &+ $0) }
        )
    }

    static func seed(_ text: String) -> UInt32 {
        var hash: Int32 = 0
        for unit in text.utf16 { hash = (hash &<< 5) &- hash &+ Int32(unit) }
        return hash.magnitude
    }

    /// 웹 버전의 mulberry32 와 같은 수열
    static func numbers(seed: UInt32) -> [Int] {
        var state = seed
        var picked = Set<Int>()
        while picked.count < 6 {
            state &+= 0x6D2B79F5
            var t = (state ^ (state >> 15)) &* (state | 1)
            t ^= t &+ ((t ^ (t >> 7)) &* (t | 61))
            let value = Double(t ^ (t >> 14)) / 4_294_967_296
            picked.insert(Int(value * 45) + 1)
        }
        return picked.sorted()
    }
}
