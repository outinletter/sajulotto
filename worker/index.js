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

function prompt({ pillars: p, elements: e, luckyDay, luckyDate, tenGod, relationType, relationLabel }) {
  return `아래 사주로 이번 주 행운일에 대한 해석을 써 주세요.
- 사주팔자: 년 ${p[0]}, 월 ${p[1]}, 일 ${p[2]}, 시 ${p[3]}
- 오행 분포: 목 ${e[0]}, 화 ${e[1]}, 토 ${e[2]}, 금 ${e[3]}, 수 ${e[4]}
- 행운일: ${luckyDay} (${luckyDate}), 십성: ${tenGod}, 지지관계: ${relationType} (${relationLabel})

규칙:
- 존댓말의 따뜻한 상담가 어조. 전체 500~600자를 절대 넘기지 말고, 소제목마다 두세 문장만 씁니다.
- 한자는 '한글(한자)' 형식.
- 마크다운 기호(#, *, -)를 쓰지 말고, 소제목은 줄 하나로 씁니다.
- 순서: 마음의 위로, 다시 일어설 힘, 재물운과 여유, 오늘의 작은 실천(색상·방향·행동).`;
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
        max_tokens: 900,
      });
      return new Response(stream, { headers: { "Content-Type": "text/event-stream", "Cache-Control": "no-store" } });
    } catch (error) {
      console.log("ai", error.message);
      return json({ error: "upstream" }, 502);
    }
  },
};
