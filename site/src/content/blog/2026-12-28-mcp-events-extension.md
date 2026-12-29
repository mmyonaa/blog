---
title: "MCP Events — 묻지 않아도 서버가 에이전트를 깨운다"
pubDate: 2026-12-28T00:35:00Z
section: "mcp"
tags: ["mcp", "mcp events", "sep-3415", "웹훅", "claude code"]
area: "T"
related: ["2026-12-16-mcp-tasks-extension", "2026-12-19-skills-over-mcp-beta"]
description: "MCP Events 확장(SEP-3415)의 세 가지 전달 방식과 커서·중복 처리, Claude Code 베타의 조건을 정리하고, 이벤트로 도는 에이전트에서 먼저 확인할 보안 항목을 짚는다."
generated: "research-synthesis"
sources:
  - url: "https://modelcontextprotocol.io/extensions/events/overview.md"
    title: "Events extension overview | Model Context Protocol"
  - url: "https://modelcontextprotocol.io/seps/3415-events-extension.md"
    title: "SEP-3415: Events Extension"
  - url: "https://github.com/modelcontextprotocol/typescript-sdk/releases/tag/%40modelcontextprotocol/server%402.6.0"
    title: "@modelcontextprotocol/server 2.6.0 릴리스 노트"
  - url: "https://claude.com/changelog/mcp-event-subscriptions-in-claude-code"
    title: "MCP events are now in beta in Claude Code | Claude by Anthropic"
  - url: "https://code.claude.com/docs/en/mcp.md"
    title: "Connect Claude Code to tools via MCP | Claude Code Docs"
---

MCP는 요청이 있어야 움직인다. 사용자나 모델이 물으면 서버가 답한다. 그래서 "빌드가 끝나면 이어서 처리해 줘" 같은 일은 에이전트가 주기적으로 되묻거나 별도 연동을 붙여야 했다. 2026년 12월, 이 빈자리를 메우는 **MCP Events** 확장이 공식 TypeScript SDK와 Claude Code에 실험·베타 단계로 들어왔다.

## 타임라인

| 날짜 | 일어난 일 |
| --- | --- |
| 2026-10-05 | SEP-3415 풀 리퀘스트 등록 |
| 2026-12-15 | Claude Code, 이벤트 구독 베타 공개 |
| 2026-12-17 | TypeScript SDK 서버 패키지 2.6.0에 실험적 API 추가 |

SEP는 Final 상태지만 확장 자체는 베타다. SDK도 마이너 릴리스에서 API가 바뀔 수 있다고 밝힌다.

## 기존 알림과 무엇이 다른가

MCP에는 이미 `notifications/resources/updated` 같은 알림이 있다. 이 알림은 무언가 바뀌었다는 사실만 알린다. "서비스 X에 P1 장애가 생겼다"처럼 조건을 걸어 구독하거나 내용을 함께 받을 수 없고, 연결이 끊긴 동안 놓친 것도 알 길이 없다.

Events에서는 서버가 `events/list`로 이벤트 종류를 공개한다. 각 종류에는 구독 인자 스키마, 내용 스키마, 지원하는 전달 방식이 붙는다.

## 전달 방식 셋

| 방식 | 메서드 | 어울리는 환경 |
| --- | --- | --- |
| Poll | `events/poll` | 상태를 들고 있기 어려운 서버리스 서버 |
| Push | `events/stream` | 로컬 stdio 서버, 연결을 유지하는 클라이언트 |
| Webhook | `events/subscribe` | 원격 서버, 연결을 유지할 수 없는 클라이언트 |

셋 다 필수는 아니다. 서버는 이벤트 종류마다 맞는 것을 고른다.

## 놓침과 중복은 받는 쪽이 챙긴다

이벤트에는 위치를 나타내는 커서가 붙는다. 클라이언트는 커서를 저장했다가 재연결할 때 넘겨 이어받는다. 여기서 세 가지를 구분해야 한다.

- **중복**: 원본 시스템에 이력이 남고 커서로 이어받는 조건에서 "최소 한 번" 전달된다. 같은 이벤트가 또 올 수 있으니 구독 안에서 `eventId`로 거른다.
- **건너뜀**: `truncated: true`가 오면 빠진 이벤트가 있을 수 있다. 도구로 현재 상태를 다시 읽는다.
- **재생 불가**: 이력이 없는 이벤트는 `cursor: null`이다. 끊긴 동안의 것은 복구되지 않는다.

결제나 배포처럼 두 번 실행되면 곤란한 작업은 이벤트를 곧바로 실행 명령으로 쓰지 말고, 신호로 받아 현재 상태를 확인한 뒤 처리하는 편이 안전하다.

## Claude Code에서 써 보려면

```bash
CLAUDE_CODE_EXPERIMENTAL_MCP_EVENTS=1 claude
```

공식 문서가 적은 주요 조건은 다음과 같다.

- Claude Code v2.1.345 이상, Pro·Max·Ultra 요금제로 로그인
- Code Mode를 끈 로컬 대화형 터미널 세션
- 프로토콜 `2026-07-28`을 쓰는 HTTP 또는 stdio 서버. claude.ai 커넥터는 아직 안 된다

종료하거나 `/clear`를 실행하면 구독도 끝난다. 사용자 메시지 없이 20번 응답하면 이벤트 반응을 멈춘다. 따라서 현재 베타는 상시 가동되는 무인 봇보다 열어 둔 세션의 보조 기능에 가깝다.

## 도입 전 체크리스트

이벤트 내용은 외부인이 쓴 글일 수 있다. 메일 제목에 지시문을 심는 프롬프트 인젝션이 사용자가 자리를 비운 사이 들어올 수 있다는 뜻이다. Claude Code 문서도 이벤트에 반응할 때 현재 권한이 그대로 쓰일 수 있다고 경고한다.

1. 신뢰하는 서버의 이벤트만, 인자로 범위를 좁혀 구독했는가
2. 이벤트를 받는 세션의 도구 권한이 필요한 만큼으로 줄어 있는가
3. 서버라면 본문 전체 대신 식별자와 요약 정보만 싣는가
4. 웹훅 수신부라면 처리 전에 서명을 검증하고 오래된 요청을 거절하는가
5. 권한이 회수되면 구독도 끊기는가

직접 시작한 긴 작업의 결과를 기다리는 경우라면 Events가 아니라 Tasks 확장이 맞다. 구분은 "내가 시킨 일인가, 밖에서 일어난 일인가"로 하면 된다.
