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

    @State private var report: SajuReport?
    @State private var errorMessage: String?
    @State private var showsPrivacy = false
    @State private var submitCount = 0
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    header
                    fields
                    Button(action: submit) {
                        Label("번호 뽑기", systemImage: "sparkles")
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 36)
                    }
                    .buttonStyle(.glassProminent)
                    .controlSize(.extraLarge)
                    .foregroundStyle(birth.count == 8 ? Color.black : Color.secondary)
                    .disabled(birth.count != 8)
                    VStack(spacing: 0) {
                        Text("재미로 보는 콘텐츠 · 당첨을 보장하지 않습니다")
                        Button("개인정보 처리방침") { showsPrivacy = true }
                            .frame(minHeight: 44)
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }
                .padding(20)
                .frame(maxWidth: 480)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background { CosmicBackground() }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("처음")
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(item: $report) { ResultView(report: $0) }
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

    private var header: some View {
        VStack(spacing: 14) {
            Sphere(color: Color(red: 0.62, green: 0.42, blue: 0.98))
                .frame(width: 104, height: 104)
                .overlay {
                    Text("運")
                        .font(.system(size: 48, weight: .black, design: .serif))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
                }
                .accessibilityHidden(true)
            Text("천기누설")
                .font(.system(.largeTitle, design: .serif, weight: .black))
            Text("사주로 고르는 이번 주 번호")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 12)
        .accessibilityElement(children: .combine)
    }

    private var fields: some View {
        VStack(spacing: 14) {
            TextField("생년월일 8자리", text: $birth)
                .keyboardType(.numberPad)
                .focused($focused)
                .font(.system(.title, design: .rounded, weight: .bold))
                .multilineTextAlignment(.center)
                .frame(minHeight: 52)
                .accessibilityLabel("생년월일 8자리, 예 19950512")
                .onChange(of: birth) { _, value in
                    let digits = String(value.filter(\.isNumber).prefix(8))
                    if digits != value { birth = digits }
                }
            Picker("달력", selection: $calendarKind) {
                ForEach(CalendarKind.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            Divider()
            row("태어난 시", "clock") {
                Picker("태어난 시", selection: $hourSlot) {
                    Text("모름").tag(-1)
                    ForEach(hourNames.indices, id: \.self) { Text(hourNames[$0]).tag($0) }
                }
            }
            row("지역", "mappin.and.ellipse") {
                Picker("지역", selection: $longitude) {
                    ForEach(City.all) { Text($0.name).tag($0.longitude) }
                }
            }
            row("이름", "person") {
                TextField("선택 입력", text: $name)
                    .focused($focused)
                    .textContentType(.name)
                    .multilineTextAlignment(.trailing)
                    .padding(.trailing, 12)
            }
        }
        .padding(18)
        .glassPanel()
    }

    private func row(_ title: String, _ systemImage: String, @ViewBuilder content: () -> some View) -> some View {
        HStack {
            Label(title, systemImage: systemImage)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Spacer(minLength: 12)
            content()
                .labelsHidden()
        }
        .frame(minHeight: 44)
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
