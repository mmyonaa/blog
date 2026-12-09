---
title: "MCP 확장 협상: capabilities.extensions로 기능을 선택적으로 더하는 법"
pubDate: 2026-12-09T19:10:02Z
section: "mcp"
tags: ["mcp", "extensions", "capability", "initialize", "협상"]
area: "C"
topicId: "mcp-extensions-negotiation"
follows: "2026-10-02-mcp-dynamic-tool-list-changed"
description: "MCP 핵심 스펙을 건드리지 않고 기능을 얹는 확장을 initialize 단계에서 어떻게 협상하는지, 한쪽만 지원할 때 안전하게 물러나는 설계를 정리한다."
---

## 왜 확장이 필요한가

MCP의 핵심 스펙은 tools, resources, prompts 같은 공통 기능만 담는다. 그런데 특정 도메인에서만 쓰는 기능, 예를 들어 인터랙티브 UI나 장시간 작업 처리까지 핵심 스펙에 넣으면 스펙이 비대해지고, 지원하지 않는 구현체는 호환성 문제를 겪는다. 그래서 핵심은 작게 두고 선택 기능을 **확장(extension)**으로 얹는 구조가 쓰인다. 확장이 동작하려면 클라이언트와 서버가 "나는 이 확장을 안다"를 서로 확인해야 하는데, 그 자리가 `initialize` 핸드셰이크의 capabilities다.

## 핸드셰이크에서 일어나는 일

MCP 연결은 클라이언트의 `initialize` 요청으로 시작한다. 양쪽은 각자 지원하는 capability를 선언하고, 서로의 선언을 본 뒤 **교집합만** 사용한다. 확장도 같은 틀을 따라 capabilities 아래 `extensions` 항목에 식별자를 키로 선언하는 방식이 쓰인다. 아래는 개념을 보이기 위한 예시이며, 식별자 형식과 설정 필드는 확장마다, 스펙 버전마다 다를 수 있다.

```json
{
  "method": "initialize",
  "params": {
    "protocolVersion": "<협상된 버전>",
    "capabilities": {
      "extensions": {
        "com.example/long-tasks": { "pollIntervalMs": 2000 }
      }
    },
    "clientInfo": { "name": "demo-client", "version": "1.0.0" }
  }
}
```

서버는 응답의 capabilities에서 자신이 지원하는 확장을 돌려준다. 키는 충돌을 피하려고 도메인 같은 네임스페이스를 앞에 붙인 식별자로 짓는 것이 관례다. 값은 그 확장 전용 설정을 담는 객체다.

## 핵심 원칙: 선언한 쪽끼리만 쓴다

확장 협상의 규칙은 단순하다. **양쪽이 모두 선언한 확장만 활성화한다.** 한쪽만 알고 있다면 그 확장은 없는 것처럼 동작해야 한다. 이 규칙이 중요한 이유는 확장을 모르는 구현체와도 기본 기능으로는 계속 통신할 수 있어야 하기 때문이다. 서버 입장에서는 클라이언트가 확장을 선언하지 않았다면 확장 전용 응답 대신 핵심 스펙만으로 표현 가능한 결과를 돌려줘야 한다.

## 서버에서의 처리 패턴

SDK 없이도 이 논리는 간단한 함수로 표현할 수 있다. 아래는 클라이언트가 보낸 선언에서 확장 사용 여부를 판정하는 자기완결적 예시다. 실제 SDK에서는 초기화 결과를 받는 지점에서 같은 판정을 하게 된다.

```ts
type Extensions = Record<string, unknown> | undefined;

const LONG_TASKS = "com.example/long-tasks";

function negotiate(client: Extensions, server: Extensions) {
  const enabled = new Set<string>();
  for (const id of Object.keys(client ?? {})) {
    if (server && id in server) enabled.add(id);
  }
  return enabled;
}

const enabled = negotiate(
  { [LONG_TASKS]: { pollIntervalMs: 2000 } },
  { [LONG_TASKS]: {} },
);

// 도구 호출 처리 시점
if (enabled.has(LONG_TASKS)) {
  // 작업 객체를 즉시 반환하고 나중에 결과를 조회하게 한다
} else {
  // 확장 없이도 되는 경로: 제한 시간 안에 끝내고 일반 결과를 반환한다
}
```

핵심은 분기 위치다. 확장 사용 여부는 연결 시점에 한 번 정해지므로, 요청 처리부는 그 결과만 보고 갈라지면 된다. 요청마다 상대의 선언을 다시 해석하지 않는다.

## 설계할 때 주의할 점

- **폴백을 먼저 설계한다.** 확장이 협상되지 않은 경우의 동작이 정의되지 않으면, 확장은 사실상 필수 기능이 되어 버린다.
- **알 수 없는 키는 무시한다.** 모르는 확장 식별자를 받았다고 연결을 끊지 않는다. 그래야 새 확장을 먼저 도입한 쪽과도 연결이 유지된다.
- **설정 값은 협상 결과의 일부로 다룬다.** 위 예시의 폴링 간격처럼 확장별 설정은 선언 시점에 교환되므로, 연결 중에 바뀌는 값으로 취급하지 않는 편이 안전하다.
- **식별자에 네임스페이스를 둔다.** 짧은 일반 단어로 지으면 다른 확장과 충돌할 수 있다.

## 정리

확장 협상은 새로운 메커니즘이라기보다 capability 교환의 연장선이다. 핵심 스펙은 작게 유지하고, 선택 기능은 양쪽이 선언했을 때만 켜며, 선언이 없으면 핵심 기능으로 물러난다. 이 세 가지만 지키면 확장을 아는 구현체와 모르는 구현체가 같은 생태계에서 공존할 수 있다. 구체적인 식별자와 필드는 사용하려는 확장의 문서와 현재 스펙 버전을 확인해 맞추면 된다.
