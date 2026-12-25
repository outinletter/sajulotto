# PROGRESS — SajuLotto

## 프로젝트 개요
- SwiftUI 네이티브 앱(표시 이름 사주로또), 스킴 `SajuLotto`, `com.addvalue.sajulotto`, 1.1.0(3), iOS 26+
- `project.yml`(XcodeGen) → `SajuLotto.xcodeproj`. 로직 `SajuLotto/Core`, 테스트 `swift test`

## 현재 상태
- 2026-12-25 전 화면 크림·골드 스타일, 번호는 금테 오방색(3안). iPhone 설치, 화면 확인 필요.
- AI 분석은 뺌(Worker가 404/1042). 코드·Android 원본은 로컬 커밋 "Android 작업 상태 보존…"에 있음.
- 로컬 커밋만 있고 푸시하지 않음(아래 주의 참고).

## 다음 할 일
- [ ] 원격 저장소 분리 여부 결정 후 푸시

## 주의사항 / 결정된 사항
- origin(outinletter/sajulotto)의 main은 `/Volumes/Data/Project/WeekPick` 과 공유되며 19커밋 앞서 있음. 그대로 pull/push 금지.
- `local.properties`는 DeepSeek 키 보관용으로 남긴 미추적 파일(커밋 금지).
- 번호는 웹 원본과 같은 규칙: 이름·주간 길일·태어난 시로 정해지고 생년월일은 시드에 직접 들어가지 않음.

## 최근 세션 로그
- 2026-12-25 — 상세 화면을 첫 화면 스타일+금테 오방색 번호로 변경, 설치 / 화면 확인 필요
- 2026-12-25 — 첫 화면을 원본 웹 디자인으로 복원, 재설치 / 화면 확인 필요
- 2026-12-25 — 3D 글라스 디자인·입력 화면 간결화, 재설치 / 화면 확인·푸시 대기
- 2026-12-25 — 네이티브 iOS 전환·설치, 불필요 파일 삭제 / 푸시 대기
