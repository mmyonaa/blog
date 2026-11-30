---
title: "MCP 파일 업로드 확장 초안: 바이트는 모델을 거치지 않는다"
pubDate: 2026-11-28T05:21:35Z
section: "mcp"
tags: ["mcp", "file-uploads", "x-mcp-file", "mrtr", "stateless"]
area: "T"
description: "MCP File Uploads Working Group이 공개한 io.modelcontextprotocol/files 초안을 MRTR 스펙과 겹쳐 읽고, 업로드 흐름과 서버 구현 체크리스트로 정리한다."
generated: "research-synthesis"
sources:
  - url: "https://blog.modelcontextprotocol.io/posts/exploring-file-uploads-and-downloads-in-mcp/"
    title: "Exploring File Uploads and Downloads in MCP (MCP Blog)"
  - url: "https://github.com/modelcontextprotocol/experimental-ext-file-uploads/blob/main/specification/draft/file-uploads.md"
    title: "File Uploads and Downloads Extension - Draft (modelcontextprotocol/experimental-ext-file-uploads)"
  - url: "https://modelcontextprotocol.io/specification/2026-07-28/basic/patterns/mrtr"
    title: "Multi Round-Trip Requests - MCP Specification 2026-07-28"
---

## 왜 파일 전송에 표준이 필요한가

파일을 받는 MCP 도구는 지금까지 base64 문자열 인자를 쓰거나 서버마다 업로드 규칙을 따로 만들었다. base64 방식은 바이트가 JSON-RPC 메시지에 그대로 실린다. 11월 10일 MCP 공식 블로그가 공개한 초안 확장 `io.modelcontextprotocol/files`는 바이트를 목적지로 직접 보내고 모델에게는 메타데이터만 보이게 하는 것이 목표다. 아직 참조 구현이 없는 Draft 단계라, 필드 이름은 바뀔 수 있다고 보고 읽어야 한다.

## 업로드: MRTR 위의 두 번 호출

서버는 `inputSchema`의 객체 속성에 `x-mcp-file`을 붙여 파일 인자임을 표시한다. 클라이언트는 `id`·`mimeType`·`size`를 담은 메타데이터를 보내고, 작은 파일만 `data`에 인라인한다. 인라인 상한은 서버가 `maxInlineBytes`로 알린다. 큰 파일은 이렇게 흐른다.

```text
1. client -> server : tools/call (메타데이터만)
2. server -> client : resultType "upload_required" + uploads[] + requestState
3. client -> target : HTTPS PUT/POST로 바이트 전송 (JSON-RPC 밖)
4. client -> server : 같은 인자 + requestState로 재시도
5. server           : 도착과 크기를 확인한 뒤에만 도구 실행
```

서버는 2단계 전에 메타데이터로 권한과 쿼터를 판단하므로, 거절될 파일은 전송되지 않는다. 이 왕복은 2026-07-28 스펙의 Multi Round-Trip Requests(MRTR) 패턴을 재사용한다. `requestState`는 서버만 해석하는 불투명 값이고 클라이언트는 그대로 돌려줄 뿐이라, 세션 없이 어느 인스턴스든 재시도를 이어받는다.

다운로드는 완료 결과의 `_meta`에 대상 목록을 싣고 클라이언트가 `GET`으로 가져가는 방식인데, 초안은 이 형태가 아직 검토 전이라고 밝힌다.

## 서버 구현 체크리스트

| 지점 | 할 일 |
| --- | --- |
| `requestState` 위조 | 공격자 입력으로 보고 HMAC·AEAD로 보호, 주체·만료를 담아 검증 |
| 중복 실행 | MRTR만으로는 1회성이 보장되지 않는다. 위험한 도구는 공유 저장소에서 한 번만 소비 |
| 업로드 위치 | 임시 스테이징에 받고 확인 후 확정 |
| 유출 | 승인 시점엔 대상이 정해지지 않으니, 호스트가 `omit` 대상 출처를 허용 목록으로 제한 |
| stdio | `url` 대상과 `credentials: "omit"`만 사용 |

## 지금 할 수 있는 일

확장을 모르는 클라이언트에는 `x-mcp-file` 도구를 숨기거나 다른 입력 방식의 변형을 보여 주라는 것이 초안의 권고라, 기존 base64 도구는 당분간 그대로 둬도 된다. 대신 인자 설계를 "메타데이터와 저장소 분리" 구조로 정리해 두면 이전 비용이 줄어든다. 의견은 `experimental-ext-file-uploads` 저장소 이슈로 받는다.
