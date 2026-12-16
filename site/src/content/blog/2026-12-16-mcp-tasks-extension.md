---
title: "MCP Tasks 확장 — 오래 걸리는 작업을 작업 객체로 다루기"
pubDate: 2026-12-16T01:24:48Z
section: "mcp"
tags: ["mcp", "tasks", "확장", "장기 실행 작업", "폴링"]
area: "C"
topicId: "mcp-tasks-extension"
follows: "2026-12-12-mcp-release-cycle-sep-3398"
description: "요청 하나가 응답 하나로 끝나지 않는 장기 작업을 MCP가 작업 객체와 폴링으로 다루는 발상과, 직접 구현할 때의 핵심 설계 포인트를 정리한다."
---

## 문제: 도구 호출은 응답을 기다리게 만든다

MCP의 `tools/call`은 요청을 보내면 결과가 올 때까지 기다리는 구조다. 도구가 1초 안에 끝나면 문제가 없다. 하지만 대용량 데이터 변환, 빌드, 리포트 생성처럼 몇 분이 걸리는 작업이면 호출자는 연결을 붙든 채 기다리거나 타임아웃으로 포기해야 한다. 연결이 끊기면 결과를 되찾을 방법도 없다.

진행 알림(progress)과 취소는 "기다리는 동안 상황을 보는 것"을 도와줄 뿐, 요청과 응답이 한 연결에 묶여 있다는 전제는 그대로다. Tasks는 이 전제를 바꾸려는 시도다. 작업을 시작하는 일과 결과를 받는 일을 분리한다.

## 핵심 발상: 작업 객체와 폴링

Tasks의 아이디어는 흔한 비동기 API 패턴과 같다.

1. 호출자가 작업을 시작하면 서버는 결과 대신 **작업 식별자**를 돌려준다.
2. 호출자는 나중에 그 식별자로 상태를 물어본다(폴링).
3. 상태가 완료가 되면 결과를 가져간다. 도중에 취소할 수도 있다.

작업 객체가 가지는 상태는 대략 다음 흐름이다. 정확한 상태 이름과 메시지 이름은 스펙 버전과 확장 초안에 따라 다를 수 있으니, 구현 전에 사용하는 버전의 문서를 확인해야 한다.

```text
working -> completed
working -> failed
working -> cancelled
working -> input_required -> working
```

`input_required`처럼 "작업 중간에 사용자 입력이 필요한" 상태를 둘 수 있다는 점이 단순 잡 큐와의 차이다. elicitation과 자연스럽게 이어진다.

## 확장으로 협상된다

Tasks는 기본 스펙에 상시 포함된 기능이라기보다 선택적으로 켜는 기능으로 다뤄진다. 그래서 `initialize` 단계에서 양쪽이 지원 여부를 협상해야 한다. 클라이언트가 지원하지 않는데 서버가 작업 식별자를 돌려주면 호출자는 그 응답을 해석하지 못한다. 서버는 상대가 지원을 선언했을 때만 작업 방식으로 응답하고, 아니면 기존처럼 동기 응답하거나 오류를 내는 폴백을 두는 편이 안전하다.

## 서버 쪽 설계 포인트

프로토콜 세부와 별개로, 직접 구현하려면 어느 구현이든 마주치는 문제가 있다. 아래는 개념을 보이기 위한 최소한의 메모리 기반 스케치다. 프로토콜 메시지가 아니라 서버 내부 저장 구조만 보여 준다.

```ts
import { randomUUID } from "node:crypto";

type Status = "working" | "completed" | "failed" | "cancelled";

interface Job {
  id: string;
  status: Status;
  result?: unknown;
  error?: string;
  abort: AbortController;
}

const jobs = new Map<string, Job>();

export function startJob(run: (signal: AbortSignal) => Promise<unknown>): string {
  const job: Job = {
    id: randomUUID(),
    status: "working",
    abort: new AbortController(),
  };
  jobs.set(job.id, job);

  run(job.abort.signal)
    .then((result) => {
      if (job.status === "working") {
        job.status = "completed";
        job.result = result;
      }
    })
    .catch((e) => {
      if (job.status === "working") {
        job.status = "failed";
        job.error = String(e);
      }
    });

  return job.id;
}

export function cancelJob(id: string): boolean {
  const job = jobs.get(id);
  if (!job || job.status !== "working") return false;
  job.status = "cancelled";
  job.abort.abort();
  return true;
}
```

이 스케치가 드러내는 설계 질문은 세 가지다.

- **저장 수명**: 완료된 결과를 얼마나 보관할지 정해야 한다. 무한정 쌓으면 메모리가 새고, 너무 빨리 지우면 호출자가 결과를 못 받는다. 만료 시간을 두는 것이 일반적이다.
- **프로세스 재시작**: 위 코드는 메모리에만 있어 서버가 죽으면 작업이 사라진다. 장기 작업이라면 디스크나 DB에 상태를 남길지 결정해야 한다.
- **접근 범위**: 작업 식별자는 추측하기 어려워야 하고, 다른 사용자의 작업을 조회할 수 없게 호출자 단위로 격리해야 한다.

## 언제 쓰고 언제 쓰지 않나

작업이 대략 수 초 안에 끝나고 진행 알림으로 충분하다면 Tasks는 과하다. 반대로 수 분 이상 걸리거나, 호출자가 연결을 유지하기 어렵거나, 결과를 나중에 다시 가져가야 한다면 작업 객체가 맞다. 판단 기준은 "호출자가 응답을 기다리며 연결을 붙들고 있어야 하는가"다.
