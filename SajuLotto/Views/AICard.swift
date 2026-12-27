import SwiftUI

struct AICard: View {
    let report: SajuReport
    /// 풀이가 끝났거나(성공·실패) 사용자가 건너뛰면 호출한다. 풀이를 받았으면 true.
    let onFinish: (Bool) -> Void

    private enum Phase: Equatable {
        case idle, loading, writing(String), loaded(String), failed(String)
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
            case .writing(let text):
                ReadingText(text: text)
                ProgressView()
                    .frame(maxWidth: .infinity)
            case .loaded(let text):
                ReadingText(text: text)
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
            Button("풀이 없이 번호 보기", role: .cancel) { onFinish(false) }
        } message: {
            Text("사주 명식(생년월일과 태어난 시를 바탕으로 계산), 오행 분포, 행운일 정보를 Cloudflare 서버에 보내 Cloudflare의 AI(Workers AI)로 해석합니다. 이름과 생년월일 숫자는 보내지 않습니다.")
        }
        .onAppear {
            guard attempt == 0 else { return }
            if consented { attempt = 1 } else { asking = true }
        }
        .task(id: attempt) { await load() }
    }

    private func button(_ title: LocalizedStringKey) -> some View {
        Button {
            if consented { attempt += 1 } else { asking = true }
        } label: {
            Label(title, systemImage: "sparkles")
        }
        .buttonStyle(PrimaryButtonStyle())
    }

    private func load() async {
        guard attempt > 0 else { return }
        phase = .loading
        do {
            let text = try await AIService.analysis(for: report) { phase = .writing($0) }
            withAnimation(reduceMotion ? nil : .smooth) { phase = .loaded(text) }
            onFinish(true)
        } catch is CancellationError {
            phase = .idle
        } catch let error as URLError {
            guard error.code != .cancelled else {
                phase = .idle
                return
            }
            phase = .failed("네트워크에 연결할 수 없습니다. 연결 상태를 확인해 주세요.")
            onFinish(false)
        } catch {
            phase = .failed((error as? AIError)?.errorDescription ?? "AI 응답을 읽지 못했습니다. 잠시 후 다시 시도해 주세요.")
            onFinish(false)
        }
    }
}

/// 풀이 글을 줄 단위로 나눠 소제목은 굵게, 글머리표 항목은 들여써서 보여준다.
private struct ReadingText: View {
    let text: String

    private var lines: [String] {
        text.split(separator: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                if line.hasPrefix("•") {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("•").accessibilityHidden(true)
                        Text(line.dropFirst().trimmingCharacters(in: .whitespaces))
                            .lineSpacing(5)
                    }
                    .padding(.leading, 12)
                } else {
                    Text(line)
                        .fontWeight(.bold)
                        .padding(.top, index == 0 ? 0 : 12)
                        .accessibilityAddTraits(.isHeader)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
