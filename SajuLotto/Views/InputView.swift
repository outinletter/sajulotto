import SwiftUI

private enum CalendarKind: String, CaseIterable, Identifiable {
    case solar = "양력", lunar = "음력", leap = "음력(윤달)"
    var id: Self { self }
}

private struct City: Identifiable {
    let name: String
    let longitude: Double
    var id: Double { longitude }

    static let all = [
        City(name: "서울/인천/경기", longitude: 127.02), City(name: "부산/울산/경남", longitude: 129.07),
        City(name: "대구/경북", longitude: 128.60), City(name: "광주/전라", longitude: 126.85),
        City(name: "대전/세종/충청", longitude: 127.38), City(name: "강원", longitude: 127.73),
        City(name: "제주", longitude: 126.53),
    ]
}

private let hourNames = ["자시 (23~01시)", "축시 (01~03시)", "인시 (03~05시)", "묘시 (05~07시)",
                         "진시 (07~09시)", "사시 (09~11시)", "오시 (11~13시)", "미시 (13~15시)",
                         "신시 (15~17시)", "유시 (17~19시)", "술시 (19~21시)", "해시 (21~23시)"]

struct InputView: View {
    @AppStorage("name") private var name = ""
    @AppStorage("birth") private var birth = ""
    @AppStorage("calendarKind") private var calendarKind = CalendarKind.solar
    @AppStorage("longitude") private var longitude = 127.02
    @AppStorage("hourSlot") private var hourSlot = -1
    @AppStorage("aiConsent") private var aiConsent = false

    @State private var report: SajuReport?
    @State private var errorMessage: String?
    @State private var showsPrivacy = false
    @State private var submitCount = 0
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 10) {
                        Image("Logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 96, height: 96)
                            .clipShape(.rect(cornerRadius: 22))
                            .accessibilityHidden(true)
                        Text("사주와 로또의 만남")
                            .font(.system(.title, design: .serif, weight: .black))
                        Text("이번 주 일요일부터 토요일까지의 기류를 분석해 사주와 가장 잘 맞는 요일을 찾고 번호를 만듭니다.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                }

                Section("태어난 정보") {
                    TextField("이름 (선택)", text: $name)
                        .focused($focused)
                        .textContentType(.name)
                    Picker("달력", selection: $calendarKind) {
                        ForEach(CalendarKind.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    TextField("생년월일 8자리 (예: 19950512)", text: $birth)
                        .keyboardType(.numberPad)
                        .focused($focused)
                        .onChange(of: birth) { _, value in
                            let digits = String(value.filter(\.isNumber).prefix(8))
                            if digits != value { birth = digits }
                        }
                    Picker("태어난 시", selection: $hourSlot) {
                        Text("모름").tag(-1)
                        ForEach(hourNames.indices, id: \.self) { Text(hourNames[$0]).tag($0) }
                    }
                    Picker("태어난 지역", selection: $longitude) {
                        ForEach(City.all) { Text($0.name).tag($0.longitude) }
                    }
                }

                Section {
                    Toggle("AI 심층 분석 사용", isOn: $aiConsent)
                    Button("개인정보 처리방침") { showsPrivacy = true }
                } footer: {
                    Text("켜면 이름(선택)과 계산된 사주 정보가 Cloudflare를 거쳐 DeepSeek로 전송되는 데 동의합니다. 끄면 기기 밖으로 아무것도 보내지 않습니다.")
                }

                Section {
                    Button(action: submit) {
                        Text("분석 및 번호 생성")
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 32)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(birth.count != 8)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                } footer: {
                    Text("재미로 보는 콘텐츠이며 당첨이나 재정적 결과를 보장하지 않습니다.")
                        .frame(maxWidth: .infinity)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("천기누설")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(item: $report) { ResultView(report: $0, usesAI: aiConsent) }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("완료") { focused = false }
                }
            }
            .sheet(isPresented: $showsPrivacy) { PrivacyView() }
            .alert("입력을 확인해 주세요", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("확인", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
            .sensoryFeedback(.impact, trigger: submitCount)
        }
    }

    private func submit() {
        focused = false
        guard let number = Int(birth), birth.count == 8 else { return }
        var (year, month, day) = (number / 10000, number / 100 % 100, number % 100)
        let currentYear = Calendar(identifier: .gregorian).component(.year, from: .now)
        guard (1900...currentYear).contains(year), (1...12).contains(month), (1...31).contains(day) else {
            errorMessage = "1900년 이후의 올바른 생년월일을 입력해 주세요."
            return
        }
        if calendarKind == .solar {
            let components = DateComponents(calendar: Calendar(identifier: .gregorian), year: year, month: month, day: day)
            guard components.isValidDate else {
                errorMessage = "달력에 없는 날짜입니다."
                return
            }
        } else {
            guard let solar = LunarConverter.solar(year: year, month: month, day: day, leap: calendarKind == .leap) else {
                errorMessage = "해당 음력 날짜가 없습니다. 윤달 여부와 날짜를 확인해 주세요."
                return
            }
            (year, month, day) = solar
        }
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        submitCount += 1
        report = SajuEngine.report(for: SajuInput(
            name: trimmed.isEmpty ? "익명" : trimmed,
            year: year, month: month, day: day,
            hourSlot: hourSlot < 0 ? nil : hourSlot,
            longitude: longitude
        ))
    }
}

extension SajuReport: Identifiable, Hashable {
    public var id: String { "\(input.name)-\(input.year)-\(input.month)-\(input.day)-\(input.hourSlot ?? -1)-\(input.longitude)" }
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

#Preview {
    InputView()
}
