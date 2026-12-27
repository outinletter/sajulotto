# App Review Notes (App Store Connect > App Review Information > Notes)

1. Screen recording: attached file `SajuLotto-demo.mov` — recorded on a physical iPhone with the latest iOS: launch, birth date input, AI consent, AI reading, number generation and share sheet. The privacy screen is reached from the link at the bottom of the first screen. The app has no account, login, user-generated content or paid features.

2. Purpose and audience: An entertainment app for Korean adults interested in Saju (Korean Four Pillars). It calculates the user's own chart, explains this week's lucky day, and creates weekly just-for-fun number sets. It does not sell tickets, accept bets or claim to predict lottery results.

How it differs from a generic fortune-telling app:
- Four Pillars are calculated on the device using astronomically computed solar terms, lunar (including leap month) conversion and regional true solar time correction.
- The weekly lucky day is chosen by scoring all seven daily pillars against the user's chart (ten gods, branch relations, weak elements), and the rule is explained inside the app.
- Five-element distribution chart and an optional AI reading based on the calculated chart.

3. How to use: enter an 8-digit birth date (e.g. 19900101) and tap the gold button. When asked, agree to or decline the AI reading; numbers appear in both cases. No permissions, login or sample files are needed. The weekly period runs from Sunday 00:00 to Saturday 19:35 Korea Standard Time (UTC+9). Outside that period (Saturday 02:35-07:00 Pacific Standard Time) the same numbers stay visible with a "closed" label; this is intended.

4. External services: Cloudflare Workers and Cloudflare Workers AI (model: Google Gemma) generate the optional reading, only after in-app consent. The name and date-of-birth digits are not sent. No third-party SDKs, analytics or ads.

5. Regional differences: none. The app is in Korean.

6. Regulated industry or protected third-party material: not applicable.
