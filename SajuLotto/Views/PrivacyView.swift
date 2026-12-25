import SwiftUI

struct PrivacyView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var deleted = false

    private let sections: [(String, String)] = [
        ("처리하는 정보와 목적", "이름(선택), 생년월일, 출생 시간 및 지역은 기기 안에서 사주를 계산하고 번호를 만드는 데만 사용합니다."),
        ("외부 전송", "이 앱은 네트워크를 사용하지 않으며 어떤 정보도 기기 밖으로 보내지 않습니다."),
        ("보관 및 삭제", "입력값은 이 기기에 저장되며 아래 버튼이나 앱 삭제로 지울 수 있습니다."),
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
                        for key in ["name", "birth", "calendarKind", "longitude", "hourSlot"] {
                            UserDefaults.standard.removeObject(forKey: key)
                        }
                        deleted = true
                    }
                    .disabled(deleted)
                }
            }
            .scrollContentBackground(.hidden)
            .background { CosmicBackground() }
            .environment(\.colorScheme, .dark)
            .navigationTitle("개인정보 처리방침")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("닫기") { dismiss() }
            }
        }
    }
}
