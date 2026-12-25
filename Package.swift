// swift-tools-version: 6.0
// 시뮬레이터 없이 사주 계산 로직을 macOS에서 테스트하기 위한 패키지: `swift test`
import PackageDescription

let package = Package(
    name: "SajuCore",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "SajuCore", path: "SajuLotto/Core"),
        .testTarget(name: "SajuCoreTests", dependencies: ["SajuCore"], path: "Tests/SajuCoreTests"),
    ]
)
