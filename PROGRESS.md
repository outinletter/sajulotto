# PROGRESS — SajuLotto

## 프로젝트 개요
- SwiftUI 네이티브 앱(표시 이름 사주로또), 스킴 `SajuLotto`, `com.addvalue.sajulotto`, 1.1.0(3), iOS 26+
- `project.yml`(XcodeGen) → `SajuLotto.xcodeproj`. 로직 `SajuLotto/Core`, 테스트 `swift test`

## 현재 상태
- 표시 이름 '사주 행운수', iPhone 전용. 심사 점검 5건 조치(2026-12-26), 빌드·테스트 확인. 마감 뒤 번호 표시 포함 최신본 iPhone 설치(2026-12-27), 화면 확인 필요.
- AI 해석: Cloudflare Worker(`worker/index.js`) + Workers AI, 스트리밍.
- 처리방침 게시: https://outinletter.github.io/privacy-policy/sajulotto.html

## 다음 할 일
- [ ] **심사 신청 중단 지점(2026-12-27)**: 번들 ID가 ASC의 삭제된 앱 '한 주 한 문장'(appId 6820099514, 미출시, 1.0.0, TestFlight 빌드 23까지)에 묶여 있음. 복원해 이름을 바꿀지(권장) 새 번들 ID를 쓸지 사용자 결정 필요. 결정 후 빌드 24로 아카이브·업로드. 스크린샷·화면 녹화도 사용자에게 받아야 함
- [ ] iPhone 화면 확인(번호 카드의 ⓘ 안내, AI 풀이, 마감 표시)
- [ ] 화면 녹화 후 심사 메모에 파일명 기입 (`app-store/review-notes.md`)
- [ ] App Store Connect: 이름·스크린샷·처리방침 URL·앱 프라이버시·연령 등급
- [ ] 4.3(운세·WeekPick 유사) 거절 위험은 남아 있음

## 주의사항 / 결정된 사항
- 아이콘은 원본 유지(금테·'사주로또' 글자 모두, 2026-12-26 사용자 결정). 표시 이름 '사주 행운수'와 글자가 다름.
- main에 푸시하면 Cloudflare가 자동으로 `npx wrangler deploy` 함. `wrangler.toml`·`worker/` 삭제 금지.
- origin(outinletter/sajulotto, 공개)은 SajuLotto 전용. WeekPick은 outinletter/weekpick. 루트 `privacy.html`은 한 주 한 문장(WeekPick) 처리방침이며 GitHub Pages로 게시 중이라 옮기기 전에는 삭제 금지.
- `local.properties`는 DeepSeek 키 보관용으로 남긴 미추적 파일(커밋 금지).
- 번호 시드 = 이름·행운일·태어난 시·사주 여덟 글자(2026-12-26 변경, 웹 원본 번호와 다름).

## 최근 세션 로그
- 2026-12-27 — 심사 신청 착수: 소스 점검 위반 없음, 아카이브(1.1.0(3)) 성공, 업로드 전 중단(기존 ASC 레코드)
- 2026-12-27 — AI 풀이 소제목 굵게, 글머리표 들여쓰기(AICard.swift), 빌드·설치 / 화면 확인 필요
- 2026-12-27 — 태어난 시 '모름'일 때 AI에 '??' 대신 모름으로 알리고 시주 언급 금지(worker)
- 2026-12-27 — AI 풀이를 소제목+글머리표(•) 형식으로 변경(worker)
- 2026-12-27 — AI 풀이가 느려(9~10초) 분량을 600자→300자 안팎, 소제목 3개로 줄임(worker)
- 2026-12-27 — 주 버튼을 D안(먹색+금색)으로, 분홍빛 테두리가 생기던 글라스 대신 테두리 없는 버튼으로 교체, 빌드·설치 / 화면 확인 필요
- 2026-12-27 — 앱 문의 이메일을 outinaddvalue@gmail.com으로 변경, 빌드·설치 / 웹 처리방침도 변경·게시 확인
- 2026-12-27 — 주 버튼을 테라코타(#A8655A)+흰 글자로 변경(시안 C), 빌드·설치 / 화면 확인 필요
- 2026-12-27 — 주 버튼을 파스텔 톤 남색(#56709C)+크림색 글자로 완화, 빌드·설치 / 화면 확인 필요
- 2026-12-27 — 주 버튼 색을 갈색에서 로고 남색+금색 글자로 변경, 빌드·설치 / 화면 확인 필요
