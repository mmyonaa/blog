---
title: "에이전트 루프 직접 구현하기 — tool_use에서 tool_result까지"
pubDate: 2026-12-23T05:24:47Z
section: "mcp"
tags: ["에이전트 루프", "tool use", "stop_reason", "claude api", "typescript"]
area: "C"
description: "모델의 도구 호출 요청을 코드가 실행하고 결과를 돌려주는 에이전트 루프를 TypeScript로 구현하며, 메시지 규칙과 종료 조건을 정리한다."
---

에이전트라고 부르는 프로그램의 중심에는 반복문 하나가 있다. 모델에게 묻고, 모델이 도구를 쓰겠다고 하면 코드가 실행하고, 결과를 붙여 다시 묻는다. 프레임워크를 쓰면 가려지는 부분이지만 직접 짜 보면 에이전트가 왜 멈추지 않는지, 왜 API 오류가 나는지 읽을 수 있게 된다. 여기서는 Claude API를 기준으로 한다.

## 루프의 흐름

모델은 직접 만든 도구를 스스로 실행하지 않는다. 실행해 달라는 요청을 응답에 담을 뿐이다.

```text
user 메시지
  -> assistant: tool_use (id, name, input)   stop_reason = "tool_use"
  -> 코드가 도구 실행
user: tool_result (tool_use_id, content)
  -> assistant: 최종 답변                     stop_reason = "end_turn"
```

`tool_result`는 별도의 역할이 아니라 `user` 메시지의 콘텐츠 블록이다. 이 API는 대화를 기억하지 않으므로 매 요청마다 지금까지의 `messages` 전체를 다시 보낸다.

## 최소 구현

Node.js 환경에서 `@anthropic-ai/sdk`를 설치하고 `ANTHROPIC_API_KEY` 환경 변수를 설정한 뒤 ES 모듈로 실행한다. API 호출에는 사용량만큼 비용이 든다. 도구는 두 수를 더하는 것 하나다.

```typescript
import Anthropic from "@anthropic-ai/sdk";

const client = new Anthropic();

const tools: Anthropic.Tool[] = [
  {
    name: "add",
    description: "두 수를 더한 값을 돌려준다.",
    input_schema: {
      type: "object",
      properties: { a: { type: "number" }, b: { type: "number" } },
      required: ["a", "b"],
    },
  },
];

function runTool(name: string, input: unknown): string {
  if (name !== "add") throw new Error(`알 수 없는 도구: ${name}`);
  const { a, b } = input as { a: unknown; b: unknown };
  if (typeof a !== "number" || typeof b !== "number") {
    throw new Error("a와 b는 숫자여야 한다");
  }
  return String(a + b);
}

const messages: Anthropic.MessageParam[] = [
  { role: "user", content: "add 도구로 1234와 5678을 더해줘." },
];

const MAX_TURNS = 10;
let finished = false;

for (let turn = 0; turn < MAX_TURNS; turn++) {
  const response = await client.messages.create({
    model: "claude-sonnet-5-6",
    max_tokens: 4096,
    tools,
    messages,
  });
  messages.push({ role: "assistant", content: response.content });

  if (response.stop_reason !== "tool_use") {
    if (response.stop_reason !== "end_turn") {
      throw new Error(`중단됨: ${response.stop_reason}`);
    }
    for (const block of response.content) {
      if (block.type === "text") console.log(block.text);
    }
    finished = true;
    break;
  }

  const results: Anthropic.ToolResultBlockParam[] = [];
  for (const block of response.content) {
    if (block.type !== "tool_use") continue;
    try {
      const output = runTool(block.name, block.input);
      results.push({ type: "tool_result", tool_use_id: block.id, content: output });
    } catch (error) {
      results.push({
        type: "tool_result",
        tool_use_id: block.id,
        content: String(error),
        is_error: true,
      });
    }
  }
  messages.push({ role: "user", content: results });
}

if (!finished) throw new Error("최대 반복 횟수를 넘겼다");
```

## 자주 틀리는 세 가지

**응답을 그대로 쌓지 않는다.** `response.content`에서 텍스트만 뽑아 기록하면 `tool_use` 블록이 사라진다. 그러면 다음에 보내는 `tool_result`가 가리킬 대상이 없어 요청이 거부된다. 받은 블록 배열을 그대로 넣는다.

**결과를 일부만 보낸다.** 한 응답에 `tool_use`가 여러 개 올 수 있다. 각각의 `id`에 대응하는 `tool_result`를 모두 만들어 바로 다음 `user` 메시지 하나에 담아야 한다. 실행에 실패했어도 빼지 말고 `is_error: true`로 돌려준다. 오류 내용이 구체적이면 모델이 인자를 고쳐 다시 시도할 수 있다.

**종료 조건을 두 가지로만 본다.** `stop_reason`은 `tool_use`와 `end_turn`만 있는 것이 아니다. `max_tokens`라면 응답이 중간에 잘린 것이므로 완료로 처리하면 안 된다. 웹 검색처럼 API 쪽에서 실행되는 서버 도구를 쓰면 `pause_turn`이 올 수 있는데, 이때는 받은 assistant 메시지를 붙인 채 다시 요청해 이어 간다. 위 예제는 서버 도구가 없으므로 예상 밖의 값은 모두 오류로 처리했다.

## 루프의 주인은 코드다

반복 횟수 상한, 입력 검증, 실행 허용 여부는 모두 이 반복문 안에서 정한다. 파일 삭제나 결제처럼 되돌리기 어려운 도구라면 `runTool` 호출 직전에 사람의 승인을 받는 단계를 두면 된다. 프롬프트에 "조심하라"고 적는 것은 부탁이지만, 코드의 조건문은 강제다.

MCP를 붙여도 구조는 같다. 도구 목록을 MCP 서버의 `tools/list`에서 받아 API의 도구 형식으로 옮기고, `runTool` 자리에서 `tools/call`을 보내면 된다. 루프는 그대로이고 도구의 공급처만 바뀐다.
