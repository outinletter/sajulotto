import SwiftUI

/// 원본 웹 첫 화면의 색과 재질
enum Paper {
    static let primary = Color(red: 0xFA / 255, green: 0xF7 / 255, blue: 0xF2 / 255)
    static let soft = Color(red: 0x3A / 255, green: 0x30 / 255, blue: 0x2E / 255)
    static let accent = Color(red: 0xD4 / 255, green: 0xA3 / 255, blue: 0x73 / 255)
    static let accentDeep = Color(red: 0xC3 / 255, green: 0x91 / 255, blue: 0x5F / 255)
    static let buttonFill = Color(red: 0x4A / 255, green: 0x42 / 255, blue: 0x3F / 255)
    static let buttonText = Color(red: 0xF6 / 255, green: 0xD8 / 255, blue: 0x8E / 255)
    static let accentText = Color(red: 0x86 / 255, green: 0x56 / 255, blue: 0x26 / 255)
}

/// 테두리와 광택 없이 색만 채운 주 버튼
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Paper.buttonText)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Paper.buttonFill, in: .capsule)
            .contentShape(.capsule)
            .opacity(isEnabled ? (configuration.isPressed ? 0.85 : 1) : 0.45)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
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

extension View {
    func inputField() -> some View {
        background(.white.opacity(0.65), in: .rect(cornerRadius: 14))
            .overlay { RoundedRectangle(cornerRadius: 14).strokeBorder(Paper.accent.opacity(0.4)).allowsHitTesting(false) }
    }
}
