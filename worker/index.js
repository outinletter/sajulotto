// 사주로또 AI 해석 중계. 앱이 보낸 사주 값만 받아 프롬프트는 서버에서 만든다(임의 프롬프트 호출 차단).
const MODEL = "@cf/google/gemma-4-26b-a4b-it";
const SYSTEM = "당신은 따뜻한 상담가이자 사주 명리학 전문가입니다. 재미로 보는 콘텐츠이므로 당첨, 투자 수익, 건강 결과를 단정하거나 보장하지 않습니다.";

const json = (body, status = 200) => Response.json(body, { status });
const text = (value, max) => typeof value === "string" && value.length > 0 && value.length <= max && !/[\r\n]/.test(value);

function valid(b) {
  return Array.isArray(b?.pillars) && b.pillars.length === 4 && b.pillars.every((p) => text(p, 4))
    && Array.isArray(b.elements) && b.elements.length === 5 && b.elements.every((n) => Number.isInteger(n) && n >= 0 && n <= 8)
    && text(b.luckyDay, 10) && text(b.luckyDate, 20) && text(b.tenGod, 10) && text(b.relationType, 20) && text(b.relationLabel, 60);
}

// 오행 순서는 앱과 같다: 목, 화, 토, 금, 수.
const ELEMENTS = [
  { name: "목(木)", color: "초록색", direction: "동쪽", action: "식물 돌보기, 숲길 산책, 새로 배울 것 하나 시작하기" },
  { name: "화(火)", color: "붉은색", direction: "남쪽", action: "햇볕 쬐기, 땀 나는 운동, 마음을 말로 표현하기" },
  { name: "토(土)", color: "노란색·황토색", direction: "머무는 자리의 중심", action: "책상 정리, 규칙적인 식사, 미뤄 둔 약속 지키기" },
  { name: "금(金)", color: "흰색·은색", direction: "서쪽", action: "안 쓰는 물건 비우기, 지출 내역 점검, 거절할 일 정하기" },
  { name: "수(水)", color: "남색·검은색", direction: "북쪽", action: "물 자주 마시기, 일기 쓰기, 일찍 잠들기" },
];

const DAY_STEMS = {
  甲: "갑목: 곧게 뻗는 큰 나무. 앞장서지만 굽히기를 어려워함",
  乙: "을목: 유연한 풀과 덩굴. 적응이 빠르지만 눈치를 많이 봄",
  丙: "병화: 한낮의 태양. 밝고 솔직하지만 금방 지치기도 함",
  丁: "정화: 촛불. 섬세하게 살피지만 속으로 오래 태움",
  戊: "무토: 큰 산. 듬직하지만 변화에 느림",
  己: "기토: 논밭의 흙. 잘 품고 챙기지만 걱정이 많음",
  庚: "경금: 원석과 무쇠. 결단이 빠르지만 말이 직설적임",
  辛: "신금: 다듬은 보석. 감각이 예리하지만 상처를 잘 받음",
  壬: "임수: 큰 강과 바다. 생각이 크고 자유롭지만 마무리가 약함",
  癸: "계수: 비와 샘물. 직관이 깊지만 감정 기복이 있음",
};

function prompt({ pillars: p, elements: e, luckyDay, luckyDate, tenGod, relationType, relationLabel }) {
  const pick = (count) => ELEMENTS.filter((_, i) => e[i] === count);
  const weak = pick(Math.min(...e));
  const strong = pick(Math.max(...e));
  // 부족한 오행이 여럿이면 사주에 따라 다른 것을 고른다.
  const seed = [...p.join("")].reduce((sum, c) => sum + c.codePointAt(0), 0);
  const need = weak[seed % weak.length];
  const names = (list) => list.map((x) => x.name).join(", ");
  return `아래 사주만의 특징을 살려 이번 주 행운일 해석을 써 주세요.
- 사주팔자: 년 ${p[0]}, 월 ${p[1]}, 일 ${p[2]}, 시 ${p[3].includes("?") ? "모름(태어난 시와 시주는 언급하지 않습니다)" : p[3]}
- 일간의 성향: ${DAY_STEMS[p[2][0]] ?? p[2][0]}
- 오행 분포: 목 ${e[0]}, 화 ${e[1]}, 토 ${e[2]}, 금 ${e[3]}, 수 ${e[4]}
- 가장 강한 오행: ${names(strong)} / 가장 약한 오행: ${names(weak)}
- 행운일: ${luckyDay} (${luckyDate}), 십성: ${tenGod}, 지지관계: ${relationType} (${relationLabel})
- 보완할 오행: ${need.name}, 색상: ${need.color}, 방향: ${need.direction}, 어울리는 행동: ${need.action}

규칙:
- 존댓말의 따뜻한 상담가 어조. 전체 300자 안팎으로 쓰고 350자를 절대 넘기지 않습니다. 소제목 아래에는 "• "로 시작하는 짧은 항목을 두 개씩 씁니다. 항목 하나는 한 줄, 한 문장입니다.
- 한자는 '한글(한자)' 형식.
- 마크다운 기호(#, *, -)를 쓰지 않습니다. 목록 기호는 "• "만 쓰고, 소제목은 기호 없이 줄 하나로 쓰며, 소제목 묶음 사이에는 빈 줄을 둡니다.
- 소제목은 세 개이며 '마음의 위로' 같은 일반적인 제목 대신 이 일간과 오행에 맞춰 직접 짓습니다.
- 순서: 타고난 성향과 이번 주에 지치기 쉬운 지점, ${tenGod}과 ${relationType}이 행운일에 뜻하는 것, 재물 습관과 작은 실천.
- 모든 항목은 위의 값 하나 이상을 근거로 씁니다. "혼자 많은 짐을 짊어지고", "큰 횡재보다" 같이 누구에게나 맞는 문장은 쓰지 않습니다.
- 색상과 방향은 위에 적힌 것만 쓰고, 실천은 어울리는 행동에서 하나를 골라 구체적으로 씁니다.
- 서술 문단은 절대 쓰지 않습니다. 소제목 바로 다음 줄부터 "• " 항목 두 줄만 씁니다. 출력 형식은 아래와 똑같습니다.
(첫째 소제목)
• (한 문장)
• (한 문장)

(둘째 소제목)
• (한 문장)
• (한 문장)

(셋째 소제목)
• (한 문장)
• (한 문장)`;
}

export default {
  async fetch(request, env) {
    if (request.method !== "POST") return json({ error: "method" }, 405);
    if (env.LIMITER) {
      const { success } = await env.LIMITER.limit({ key: request.headers.get("cf-connecting-ip") ?? "unknown" });
      if (!success) return json({ error: "rate_limited" }, 429);
    }
    const raw = await request.text();
    if (raw.length > 2000) return json({ error: "too_large" }, 413);
    let body;
    try { body = JSON.parse(raw); } catch { return json({ error: "bad_request" }, 400); }
    if (!valid(body)) return json({ error: "bad_request" }, 400);
    try {
      // 첫 글자부터 바로 보이도록 SSE 그대로 흘려보낸다.
      const stream = await env.AI.run(MODEL, {
        stream: true,
        messages: [{ role: "system", content: SYSTEM }, { role: "user", content: prompt(body) }],
        chat_template_kwargs: { enable_thinking: false },
        temperature: 0.7,
        max_tokens: 600,
      });
      return new Response(stream, { headers: { "Content-Type": "text/event-stream", "Cache-Control": "no-store" } });
    } catch (error) {
      console.log("ai", error.message);
      return json({ error: "upstream" }, 502);
    }
  },
};
