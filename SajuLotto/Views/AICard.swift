import SwiftUI

struct AICard: View {
    let report: SajuReport

    private enum Phase: Equatable {
        case idle, loading, loaded(String), failed(String)
    }

    @AppStorage("aiConsent") private var consented = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase = Phase.idle
    @State private var asking = false
    @State private var attempt = 0

    var body: some View {
        Card(title: "AI 사주 해석") {
            switch phase {
            case .idle:
                Text("사주 명식과 이번 주 행운일을 AI가 풀어 드립니다.")
                    .font(.subheadline)
                button("AI 해석 보기")
            case .loading:
                ProgressView("해석하는 중입니다")
                    .frame(maxWidth: .infinity, minHeight: 80)
            case .loaded(let text):
                Text(text)
                    .lineSpacing(5)
                    .textSelection(.enabled)
                    .transition(.opacity)
                Text("AI가 작성한 글이라 부정확할 수 있습니다.")
                    .font(.footnote)
                    .foregroundStyle(Paper.soft.opacity(0.65))
            case .failed(let message):
                Text(message).font(.subheadline)
                button("다시 시도")
            }
        }
        .alert("AI 해석을 위해 정보를 보낼까요?", isPresented: $asking) {
            Button("동의하고 보기") {
                consented = true
                attempt += 1
            }
            Button("취소", role: .cancel) {}
        } message: {
            Text("사주 명식(생년월일과 태어난 시를 바탕으로 계산), 오행 분포, 행운일 정보를 Cloudflare 서버에 보내 Cloudflare의 AI(Workers AI)로 해석합니다. 이름과 생년월일 숫자는 보내지 않습니다.")
        }
        .task(id: attempt) { await load() }
    }

    private func button(_ title: LocalizedStringKey) -> some View {
        Button {
            if consented { attempt += 1 } else { asking = true }
        } label: {
            Label(title, systemImage: "sparkles")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(LinearGradient(colors: [Paper.accent, Paper.accentDeep], startPoint: .top, endPoint: .bottom),
                            in: .rect(cornerRadius: 14))
        }
        .buttonStyle(PressButtonStyle())
    }

    private func load() async {
        guard attempt > 0 else { return }
        phase = .loading
        do {
            let text = try await AIService.analysis(for: report)
            withAnimation(reduceMotion ? nil : .smooth) { phase = .loaded(text) }
        } catch is CancellationError {
            phase = .idle
        } catch let error as URLError {
            phase = error.code == .cancelled ? .idle : .failed("네트워크에 연결할 수 없습니다. 연결 상태를 확인해 주세요.")
        } catch {
            phase = .failed((error as? AIError)?.errorDescription ?? "AI 응답을 읽지 못했습니다. 잠시 후 다시 시도해 주세요.")
        }
    }
}
