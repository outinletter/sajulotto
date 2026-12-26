import SwiftUI

struct PrivacyView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var deleted = false

    private let sections: [(String, String)] = [
        ("처리하는 정보와 목적", "이름(선택), 생년월일, 출생 시간 및 지역은 기기 안에서 사주를 계산하고 번호를 만드는 데 사용합니다."),
        ("외부 전송", "AI 사주 해석에 동의하고 요청한 경우에만 사주 명식(생년월일과 태어난 시를 바탕으로 계산), 오행 분포, 행운일 정보를 Cloudflare 서버에 보내 Cloudflare의 AI(Workers AI)로 해석 글을 만듭니다. 이름과 생년월일 숫자는 보내지 않습니다. Cloudflare는 응답 전달과 요청 횟수 제한을 위해 IP 주소를 받으며, 개발자는 저장하지 않습니다. 보낸 정보에는 Cloudflare의 처리방침이 적용됩니다. 그 밖의 기능은 기기 밖으로 정보를 보내지 않습니다."),
        ("보관 및 삭제", "입력값과 AI 해석 글은 이 기기에 저장되며 아래 버튼이나 앱 삭제로 지울 수 있습니다."),
        ("아동 및 오락 목적", "아동을 대상으로 하지 않습니다. 사주와 번호는 오락 목적이며 당첨이나 재정적 결과를 보장하지 않습니다."),
        ("문의", "outinletter@daum.net"),
    ]

    var body: some View {
        NavigationStack {
            List {
                ForEach(sections, id: \.0) { title, text in
                    Section(title) { Text(text) }
                }
                Section {
                    Link("웹에서 전체 처리방침 보기", destination: URL(string: "https://outinletter.github.io/privacy-policy/sajulotto.html")!)
                        .frame(minHeight: 44)
                }
                Section {
                    Button(deleted ? "삭제했습니다" : "기기에 저장된 정보 삭제", role: .destructive) {
                        for key in ["name", "birth", "calendarKind", "longitude", "hourSlot", "aiConsent", AIService.cacheKey] {
                            UserDefaults.standard.removeObject(forKey: key)
                        }
                        deleted = true
                    }
                    .disabled(deleted)
                }
            }
            .scrollContentBackground(.hidden)
            .background { PaperBackground() }
            .navigationTitle("개인정보 처리방침")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("닫기") { dismiss() }
            }
        }
    }
}
