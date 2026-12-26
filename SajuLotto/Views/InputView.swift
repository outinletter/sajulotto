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

/// 화면 끝에서 내용이 끌려 내려오지 않게 한다. 내용이 화면보다 길면 스크롤은 된다.
private struct NoBounce: UIViewRepresentable {
    final class Probe: UIView {
        override func layoutSubviews() {
            super.layoutSubviews()
            var view = superview
            while let current = view, !(current is UIScrollView) { view = current.superview }
            (view as? UIScrollView)?.bounces = false
        }
    }

    func makeUIView(context: Context) -> Probe { Probe() }
    func updateUIView(_ uiView: Probe, context: Context) { uiView.setNeedsLayout() }
}

struct InputView: View {
    @AppStorage("name") private var name = ""
    @AppStorage("birth") private var birth = ""
    @AppStorage("calendarKind") private var calendarKind = CalendarKind.solar
    @AppStorage("longitude") private var longitude = 127.02
    @AppStorage("hourSlot") private var hourSlot = -1

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var floating = false
    @State private var report: SajuReport?
    @State private var errorMessage: String?
    @State private var showsPrivacy = false
    @State private var submitCount = 0
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    header
                    card
                    VStack(spacing: 0) {
                        Text("재미로 보는 콘텐츠 · 당첨을 보장하지 않습니다")
                        Button("개인정보 처리방침") { showsPrivacy = true }
                            .foregroundStyle(Paper.accentText)
                            .underline()
                            .frame(minHeight: 44)
                    }
                    .font(.footnote)
                    .foregroundStyle(Paper.soft.opacity(0.7))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 24)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
                .background { NoBounce() }
            }
            .background { PaperBackground() }
            .foregroundStyle(Paper.soft)
            .tint(Paper.accent)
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
        .preferredColorScheme(.light)
    }

    private var header: some View {
        VStack(spacing: 8) {
            Image("Logo")
                .resizable()
                .scaledToFit()
                .frame(width: 96, height: 96)
                .clipShape(.rect(cornerRadius: 24))
                .overlay { RoundedRectangle(cornerRadius: 24).strokeBorder(Paper.accent.opacity(0.2), lineWidth: 2) }
                .shadow(color: Paper.soft.opacity(0.08), radius: 4, y: 2)
                .padding(.bottom, 16)
                .accessibilityHidden(true)
            Text("✧ 천 기 누 설 ✧")
                .font(.system(.caption, design: .serif, weight: .bold))
                .tracking(2)
                .foregroundStyle(Paper.accent)
                .accessibilityLabel("천기누설")
            Text("사주와 행운수의 만남")
                .font(.system(.largeTitle, design: .serif, weight: .black))
                .minimumScaleFactor(0.7)
                .lineLimit(1)
                .padding(.bottom, 8)
            Text("이번 주 사주 행운일을 고르고 재미로 보는 번호를 만듭니다.")
                .font(.subheadline)
                .foregroundStyle(Paper.soft.opacity(0.8))
        }
        .multilineTextAlignment(.center)
        .offset(y: floating ? -8 : 0)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) { floating = true }
        }
    }

    private var card: some View {
        VStack(spacing: 20) {
            VStack(spacing: 4) {
                Text("운명의 정보 입력")
                    .font(.system(.title3, design: .serif, weight: .bold))
                    .foregroundStyle(Paper.accent)
                    .accessibilityAddTraits(.isHeader)
                Text("태어난 시각이 정확할수록 좋습니다.")
                    .font(.caption)
                    .foregroundStyle(Paper.soft.opacity(0.65))
            }
            fields
            Button(action: submit) {
                Text("분석 및 번호 생성 ☯")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(LinearGradient(colors: [Paper.accent, Paper.accentDeep], startPoint: .topLeading, endPoint: .bottomTrailing),
                                in: .rect(cornerRadius: 14))
                    .shadow(color: Paper.accent.opacity(0.25), radius: 8, y: 4)
            }
            .buttonStyle(PressButtonStyle())
            .disabled(birth.count != 8)
            .opacity(birth.count == 8 ? 1 : 0.55)
        }
        .padding(22)
        .background(.white.opacity(0.85), in: .rect(cornerRadius: 18))
        .overlay { RoundedRectangle(cornerRadius: 18).strokeBorder(Paper.accent.opacity(0.3)) }
        .shadow(color: Paper.soft.opacity(0.05), radius: 10, y: 4)
    }

    private var fields: some View {
        VStack(spacing: 12) {
            TextField("생년월일 8자리", text: $birth)
                .keyboardType(.numberPad)
                .focused($focused)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .multilineTextAlignment(.center)
                .frame(minHeight: 52)
                .inputField()
                .accessibilityLabel("생년월일 8자리, 예 19950512")
                .onChange(of: birth) { _, value in
                    let digits = String(value.filter(\.isNumber).prefix(8))
                    if digits != value { birth = digits }
                    if digits.count == 8 { focused = false }
                }
            Picker("달력", selection: $calendarKind) {
                ForEach(CalendarKind.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            VStack(spacing: 0) {
                row("태어난 시", "clock") {
                    Picker("태어난 시", selection: $hourSlot) {
                        Text("모름").tag(-1)
                        ForEach(hourNames.indices, id: \.self) { Text(hourNames[$0]).tag($0) }
                    }
                }
                Divider()
                row("지역", "mappin.and.ellipse") {
                    Picker("지역", selection: $longitude) {
                        ForEach(City.all) { Text($0.name).tag($0.longitude) }
                    }
                }
                Divider()
                row("이름", "person") {
                    TextField("선택 입력", text: $name)
                        .focused($focused)
                        .textContentType(.name)
                        .multilineTextAlignment(.trailing)
                        .padding(.trailing, 12)
                }
            }
            .padding(.leading, 14)
            .padding(.trailing, 4)
            .inputField()
        }
    }

    private func row(_ title: String, _ systemImage: String, @ViewBuilder content: () -> some View) -> some View {
        HStack {
            Label(title, systemImage: systemImage)
                .foregroundStyle(Paper.accentText)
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
