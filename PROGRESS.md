# PROGRESS — SajuLotto

## 프로젝트 개요
- SwiftUI 네이티브 앱(표시 이름 사주로또), 스킴 `SajuLotto`, `com.addvalue.sajulotto`, 1.1.0(3), iOS 26+
- `project.yml`(XcodeGen) → `SajuLotto.xcodeproj`. 로직 `SajuLotto/Core`, 테스트 `swift test`

## 현재 상태
- 표시 이름 '사주 행운수', iPhone 전용. 심사 점검 5건 조치(2026-12-26), 빌드·테스트 확인. 마감 뒤 번호 표시 포함 최신본 iPhone 설치(2026-12-27), 화면 확인 필요.
- AI 해석: Cloudflare Worker(`worker/index.js`) + Workers AI, 스트리밍.
- 처리방침 게시: https://outinletter.github.io/privacy-policy/sajulotto.html

## 다음 할 일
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
- 2026-12-27 — 주 버튼을 테라코타(#A8655A)+흰 글자로 변경(시안 C), 빌드 / 설치·화면 확인 필요
- 2026-12-27 — 주 버튼을 파스텔 톤 남색(#56709C)+크림색 글자로 완화, 빌드·설치 / 화면 확인 필요
- 2026-12-27 — 주 버튼 색을 갈색에서 로고 남색+금색 글자로 변경, 빌드·설치 / 화면 확인 필요
- 2026-12-27 — 글라스 버튼 글자가 어둡게 묻히던 것을 흰색으로, 버튼 높이 축소, 빌드·설치 / 화면 확인 필요
- 2026-12-27 — 시안 적용: 금색 글자 진하게(#865626), 주 버튼 glassProminent, ☯·설명 문구 제거, 헤더는 한 번만 등장, 빌드·설치 / 화면 확인 필요
- 2026-12-27 — 결과 화면 카드 정리: 번호 규칙은 ⓘ 시트, 명식·오행 그래프 합침, 기본 풀이 3장은 AI 해석이 없을 때만, 빌드·설치 / 화면 확인 필요
- 2026-12-27 — 처리방침 화면 맨 위에 '저장된 정보 삭제 방법'과 삭제 버튼 배치, 빌드·설치 / 화면 확인 필요
- 2026-12-27 — 첫 화면 끌어내리기 막음(bounces=false), 생년월일 8자리 입력 시 키보드 닫기, iPhone 설치 / 화면 확인 필요
- 2026-12-27 — AI 풀이가 사주마다 비슷해 서버 지시문에 일간 성향·강약 오행·색상·방향을 계산해 넣음(worker) / 앱의 저장된 풀이는 삭제 후 다시 받기
- 2026-12-27 — 마감 뒤에도 번호를 '마감' 표시와 함께 보여 주고 공유 가능, 심사 메모 갱신, 빌드·테스트, 설치 / 화면 확인 필요
