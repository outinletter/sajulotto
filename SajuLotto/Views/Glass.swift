import SwiftUI

/// 깊은 밤하늘 위로 천천히 떠다니는 빛 덩어리. 유리 재질이 굴절할 배경이 된다.
struct CosmicBackground: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drifting = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.05, green: 0.04, blue: 0.13), Color(red: 0.10, green: 0.05, blue: 0.20),
                                    Color(red: 0.02, green: 0.07, blue: 0.14)],
                           startPoint: .top, endPoint: .bottom)
            orb(Color(red: 0.55, green: 0.30, blue: 0.98), size: 340, from: CGSize(width: -130, height: -270), to: CGSize(width: -60, height: -190))
            orb(Color(red: 0.98, green: 0.45, blue: 0.62), size: 280, from: CGSize(width: 150, height: -40), to: CGSize(width: 100, height: 60))
            orb(Color(red: 0.16, green: 0.72, blue: 0.86), size: 320, from: CGSize(width: -110, height: 300), to: CGSize(width: 40, height: 260))
            orb(Color(red: 1.00, green: 0.76, blue: 0.38), size: 180, from: CGSize(width: 140, height: 380), to: CGSize(width: 120, height: 270))
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 9).repeatForever(autoreverses: true)) { drifting = true }
        }
    }

    private func orb(_ color: Color, size: CGFloat, from: CGSize, to: CGSize) -> some View {
        Circle()
            .fill(RadialGradient(colors: [color.opacity(0.75), color.opacity(0)], center: .center,
                                 startRadius: 0, endRadius: size / 2))
            .frame(width: size, height: size)
            .offset(drifting ? to : from)
    }
}

extension View {
    /// 리퀴드 글라스 판 + 빛 받는 테두리 + 그림자로 두께감을 준다.
    func glassPanel(cornerRadius: CGFloat = 28) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return self
            .glassEffect(.regular, in: shape)
            .overlay {
                shape.strokeBorder(
                    LinearGradient(colors: [.white.opacity(0.55), .white.opacity(0.06), .white.opacity(0.22)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 1)
                .allowsHitTesting(false)
            }
            .shadow(color: .black.opacity(0.35), radius: 18, y: 12)
    }
}

/// 광택이 있는 입체 구슬
struct Sphere: View {
    let color: Color

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            Circle()
                .fill(color)
                .overlay {
                    Circle().fill(RadialGradient(colors: [.white.opacity(0.55), .clear, .black.opacity(0.45)],
                                                 center: UnitPoint(x: 0.35, y: 0.28),
                                                 startRadius: 0, endRadius: size * 0.75))
                }
                .overlay(alignment: .top) {
                    Ellipse()
                        .fill(LinearGradient(colors: [.white.opacity(0.85), .white.opacity(0.05)], startPoint: .top, endPoint: .bottom))
                        .frame(width: size * 0.56, height: size * 0.30)
                        .padding(.top, size * 0.06)
                }
                .overlay { Circle().strokeBorder(.white.opacity(0.25), lineWidth: 0.8) }
                .shadow(color: color.opacity(0.55), radius: size * 0.14, y: size * 0.12)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}
