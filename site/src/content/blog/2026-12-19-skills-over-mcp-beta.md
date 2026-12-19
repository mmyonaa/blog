---
title: "Skills over MCP — 서버가 도구와 함께 사용 설명서를 배포한다"
pubDate: 2026-12-19T10:54:49Z
section: "mcp"
tags: ["mcp", "skills over mcp", "claude code", "agent skills", "elicitation"]
area: "T"
description: "2026년 11월 베타로 공개된 Skills over MCP가 무엇을 바꾸는지, 서버 작성자가 지켜야 할 규약과 사용자가 알아야 할 신뢰 경계를 정리한다."
generated: "research-synthesis"
sources:
  - url: "https://claude.com/changelog/mcp-servers-now-deliver-skills"
    title: "MCP servers now deliver skills | Claude by Anthropic"
  - url: "https://modelcontextprotocol.io/extensions/skills/overview"
    title: "Skills extension overview | Model Context Protocol"
  - url: "https://clauding.de/en/posts/mcp-skills-tasks-elicitation-claude"
    title: "MCP servers can now ship skills, and Tasks and Elicitation are generally available | Clauding"
  - url: "https://latenightsoftwares.com/skills-over-mcp-explained"
    title: "Skills over MCP explained | Late Night Softwares"
---

## 무슨 일이 있었나

2026년 11월 24일경 Anthropic은 MCP 서버가 도구(tool)뿐 아니라 스킬(skill)도 함께 내려줄 수 있는 "Skills over MCP"를 베타로 공개했다. 같은 발표에서 Tasks와 Elicitation은 정식 제공(GA)으로 올라갔다고 보도되었다. 도구 이름과 설명은 서버가 무엇을 할 수 있는지만 알려 줄 뿐, 특정 작업을 어떤 순서와 규칙으로 처리할지는 알려 주지 못한다. 스킬은 그 빈칸을 채우는 사용 설명서다.

## 규약의 핵심

MCP 공식 문서에 따르면 이 기능은 공식 확장 `io.modelcontextprotocol/skills`이며 제안서(SEP-2640)는 Final 상태다. 스킬은 `SKILL.md`와 부속 파일로 이뤄진 디렉터리이고, 새 전송 수단을 만들지 않고 기존 Resources 위에서 발견과 읽기만 정의한다.

- 서버는 `resources` capability와 이 확장을 함께 선언하고 `skills/list`, `skills/get`을 구현해야 한다.
- `SKILL.md`는 `name`, `description`을 담은 프론트매터로 시작하고, 상위 디렉터리 이름이 `name`과 같아야 한다.
- 목록에는 파일마다 URI, SHA-256 digest, 바이트 크기를 담은 매니페스트가 들어간다.
- 호스트는 필요해지기 전에는 파일을 미리 읽지 않고, 읽은 뒤에는 digest와 크기를 검증한다.

## 신뢰 경계 체크리스트

Anthropic 변경 기록은 서버가 스킬을 언제든 바꿀 수 있고 스킬이 코드 실행을 지시할 수 있으므로 신뢰하는 서버만 쓰라고 경고한다. 규약 쪽 장치는 다음과 같다.

| 항목 | 내용 |
| --- | --- |
| 변경 감지 | 파일이 추가·삭제·변경되면 저장된 승인이 무효가 된다 |
| 내용 취급 | 스킬 본문은 신뢰할 수 없는 입력으로 다룬다 |
| 출처 격리 | 다른 서버의 자원을 읽으려면 호출마다 명시적 승인이 필요하다 |
| 동적 스킬 | digest가 없는 생성형 스킬은 호스트가 거절할 수 있다 |

다만 Claude Code의 기본 auto 모드에서는 ask 규칙이나 커넥터의 Ask 설정이 없으면 스킬이 묻지 않고 로드될 수 있다는 점이 변경 기록에 적혀 있다. 확인하고 싶다면 승인 모드를 바꾸거나 규칙을 걸어야 한다.

## 제공 범위와 출처 간 차이

Pro·Max·Ultra는 기본 활성이고 Team·Enterprise는 관리자가 켜야 한다. 베타 동안 클라우드 세션, SDK 등에서는 쓸 수 없다. 최소 버전은 출처가 갈린다. Anthropic 변경 기록은 Claude Code v2.1.331 이상이라고 쓰고, 한 해설 글은 변경 기록의 항목이 v2.1.332에 있다고 전한다. 정확한 경계가 불분명하니 최신 버전으로 올리는 편이 안전하다.

## 서버 작성자에게 의미하는 것

도구 사이에 순서나 사내 규칙이 있다면 이제 서버가 그 지침까지 배포하고 버전을 함께 관리할 수 있다. 서버를 만든다면 확인할 것은 세 가지다. 선언과 두 메서드 구현, 매니페스트의 digest가 실제 제공하는 바이트에서 계산됐는지, 그리고 스킬 하나가 대략 512개 파일 또는 16 MiB를 넘지 않는지다. 스킬이 곧 서버가 사용자의 에이전트에게 주입하는 지시문이라는 점을 잊지 말아야 한다. 지시문을 바꾸는 권한이 서버에 있으니, 도입하는 쪽은 서버 신뢰 평가와 승인 정책을 먼저 정하는 것이 순서다.
