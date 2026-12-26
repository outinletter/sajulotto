import Foundation
import Testing
@testable import SajuCore

struct SajuEngineTests {
    // 기준값은 웹 버전(index.html)의 generateSeed·mulberry32 출력
    @Test func numbersMatchWebVersion() {
        #expect(SajuEngine.seed("익명2026-12-24unknown2026-12-24") == 826436218)
        #expect(SajuEngine.numbers(seed: 826436218 + 77) == [4, 10, 13, 33, 34, 40])
        #expect(SajuEngine.numbers(seed: 826436218 + 222) == [9, 13, 17, 18, 24, 29])
        #expect(SajuEngine.seed("홍길동2026-12-2662026-12-26") == 1740629848)
        #expect(SajuEngine.numbers(seed: 1740629848 + 111) == [3, 17, 28, 35, 41, 44])
    }

    @Test func solarTermsMatchAlmanac() {
        // 2024년 입춘: 2월 4일 17:27 KST
        let expected = SolarTerms.koreaDate(2024, 2, 4, 17, 27)
        #expect(abs(SolarTerms.jeol(year: 2024, month: 2).timeIntervalSince(expected)) < 15 * 60)
    }

    @Test func pillarsAroundIpchun() {
        func pillars(_ day: Int) -> [String] {
            SajuEngine.pillars(for: SajuInput(name: "a", year: 2024, month: 2, day: day, hourSlot: nil, longitude: 127.02))
                .prefix(3).map { $0.stem + $0.branch }
        }
        #expect(pillars(3) == ["癸卯", "乙丑", "丁酉"])
        #expect(pillars(10) == ["甲辰", "丙寅", "甲辰"])
    }

    @Test func weekClosesBeforeSaturdayDraw() {
        func korea(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
            SolarTerms.koreaDate(2026, 12, day, hour, minute)
        }
        let monday = korea(21, 12, 0)
        #expect(SajuEngine.isOpen(luckyDate: monday, now: korea(20, 0, 0)))    // 일요일 0시
        #expect(SajuEngine.isOpen(luckyDate: monday, now: korea(26, 19, 34)))
        #expect(!SajuEngine.isOpen(luckyDate: monday, now: korea(26, 19, 35)))
        #expect(!SajuEngine.isOpen(luckyDate: monday, now: korea(27, 0, 0)))   // 다음 주
    }

    @Test func numbersDependOnBirthDate() {
        let today = SolarTerms.koreaDate(2026, 12, 21, 12, 0)
        func report(_ year: Int) -> SajuReport {
            SajuEngine.report(for: SajuInput(name: "익명", year: year, month: 5, day: 12, hourSlot: nil, longitude: 127.02), today: today)
        }
        #expect(report(1990).numberSets == report(1990).numberSets)
        // 60일 주기가 같아 일주가 겹치지 않는 두 해: 연주·월주까지 번호에 반영된다
        #expect(report(1990).numberSets != report(1991).numberSets)
    }
}
