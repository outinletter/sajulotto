import SwiftUI

struct PrivacyView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var deleted = false

    private let sections: [(String, String)] = [
        ("처리하는 정보와 목적", "이름(선택), 생년월일, 출생 시간 및 지역은 사주 계산과 맞춤형 결과 생성에 사용합니다. AI 심층 분석에는 계산된 사주팔자, 오행 분포 및 행운일을 사용합니다."),
        ("외부 전송", "사주 계산은 기기 안에서 이루어집니다. AI 심층 분석을 켠 경우에만 이름(입력한 경우)과 계산된 사주 정보가 HTTPS로 Cloudflare Worker와 DeepSeek API에 전송됩니다."),
        ("보관 및 삭제", "개발자 서버는 AI 요청 내용을 데이터베이스에 저장하지 않습니다. 입력값과 분석 결과는 이 기기에 저장되며 아래 버튼이나 앱 삭제로 지울 수 있습니다. 외부 처리업체의 보관은 각 업체의 정책을 따릅니다."),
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
                    Button(deleted ? "삭제했습니다" : "기기에 저장된 정보 삭제", role: .destructive) {
                        for key in ["name", "birth", "calendarKind", "longitude", "hourSlot", "aiConsent"] {
                            UserDefaults.standard.removeObject(forKey: key)
                        }
                        AIService.clearCache()
                        deleted = true
                    }
                    .disabled(deleted)
                }
            }
            .navigationTitle("개인정보 처리방침")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("닫기") { dismiss() }
            }
        }
    }
}
