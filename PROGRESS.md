# PROGRESS — SajuLotto

## 프로젝트 개요
- SwiftUI 네이티브 앱(표시 이름 사주로또), 스킴 `SajuLotto`, `com.addvalue.sajulotto`, 1.1.0(3), iOS 26+
- `project.yml`(XcodeGen) → `SajuLotto.xcodeproj`. 로직 `SajuLotto/Core`, 테스트 `swift test`

## 현재 상태
- 2026-12-25 전 화면 크림·골드 스타일, 번호는 금테 오방색(3안). iPhone 설치, 화면 확인 필요.
- AI 해석: Cloudflare Worker(`worker/index.js`) + Workers AI. 서버 응답 확인함, 앱 화면은 확인 필요.
- origin/main에 푸시함(이력 보존 병합, 강제 푸시 없음).

## 다음 할 일
- [ ] iPhone에서 화면·AI 해석 확인
- [ ] 심사 전: 웹 개인정보 처리방침(AI 전송 고지) 게시

## 주의사항 / 결정된 사항
- main에 푸시하면 Cloudflare가 자동으로 `npx wrangler deploy` 함. `wrangler.toml`·`worker/` 삭제 금지.
- origin(outinletter/sajulotto, 공개)은 SajuLotto 전용. WeekPick은 outinletter/weekpick. 루트 `privacy.html`은 한 주 한 문장(WeekPick) 처리방침이며 GitHub Pages로 게시 중이라 옮기기 전에는 삭제 금지.
- `local.properties`는 DeepSeek 키 보관용으로 남긴 미추적 파일(커밋 금지).
- 번호는 웹 원본과 같은 규칙: 이름·주간 길일·태어난 시로 정해지고 생년월일은 시드에 직접 들어가지 않음.

## 최근 세션 로그
- 2026-12-25 — AI 풀이 스트리밍·분량 축소(9~23초→2~6초), 풀이 후 번호 생성, 설치 / 화면 확인 필요
- 2026-12-25 — AI 해석 연결(Workers AI, 전송 동의, 처리방침 갱신), Worker 배포·iPhone 설치 / 화면 확인 필요
- 2026-12-25 — origin/main을 SajuLotto 내용으로 병합해 푸시(WeekPick 이력 보존, privacy.html 유지)
- 2026-12-25 — 상세 화면을 첫 화면 스타일+금테 오방색 번호로 변경, 설치 / 화면 확인 필요
- 2026-12-25 — 첫 화면을 원본 웹 디자인으로 복원, 재설치 / 화면 확인 필요
- 2026-12-25 — 3D 글라스 디자인·입력 화면 간결화, 재설치 / 화면 확인·푸시 대기
- 2026-12-25 — 네이티브 iOS 전환·설치, 불필요 파일 삭제 / 푸시 대기
