import SwiftUI

@main
struct SajuLottoApp: App {
    var body: some Scene {
        WindowGroup {
            InputView()
                .preferredColorScheme(.dark)
                .tint(Color.accentColor)
        }
    }
}
