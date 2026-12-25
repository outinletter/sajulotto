import SwiftUI

/// 원본 웹 첫 화면의 색과 재질
enum Paper {
    static let primary = Color(red: 0xFA / 255, green: 0xF7 / 255, blue: 0xF2 / 255)
    static let soft = Color(red: 0x3A / 255, green: 0x30 / 255, blue: 0x2E / 255)
    static let accent = Color(red: 0xD4 / 255, green: 0xA3 / 255, blue: 0x73 / 255)
    static let accentDeep = Color(red: 0xC3 / 255, green: 0x91 / 255, blue: 0x5F / 255)
    static let accentText = Color(red: 0xA2 / 255, green: 0x72 / 255, blue: 0x44 / 255)
}

struct PaperBackground: View {
    var body: some View {
        ZStack {
            Paper.primary
            RadialGradient(colors: [Color(red: 224 / 255, green: 204 / 255, blue: 190 / 255).opacity(0.35), .clear],
                           center: .top, startRadius: 0, endRadius: 520)
        }
        .ignoresSafeArea()
    }
}

struct PressButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
}

extension View {
    func inputField() -> some View {
        background(.white.opacity(0.65), in: .rect(cornerRadius: 14))
            .overlay { RoundedRectangle(cornerRadius: 14).strokeBorder(Paper.accent.opacity(0.4)).allowsHitTesting(false) }
    }
}
