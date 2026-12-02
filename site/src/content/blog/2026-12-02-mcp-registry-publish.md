---
title: "MCP Registry에 서버 등록하기 — server.json 쓰기"
pubDate: 2026-12-02T00:02:56Z
section: "mcp"
tags: ["mcp", "mcp-registry", "server.json", "mcp-publisher", "npm"]
area: "C"
topicId: "mcp-registry-publish"
follows: "2026-11-28-mcp-file-uploads-extension"
description: "MCP Registry가 무엇을 저장하는지, server.json의 핵심 필드와 네임스페이스 검증, mcp-publisher로 등록하는 흐름을 정리한다."
---

직접 만든 MCP 서버를 다른 사람이 쓰게 하려면 코드를 npm이나 PyPI에 올리는 것만으로는 부족하다. 클라이언트와 사용자가 "어떤 서버가 있고, 어떻게 실행하는지"를 찾을 곳이 필요하다. MCP Registry는 그 목록을 맡는 공식 레지스트리다. 이 글은 서버를 등록할 때 쓰는 `server.json`의 구조와 등록 흐름을 정리한다. 레지스트리는 계속 바뀌는 프로젝트라 필드 이름과 스키마 버전은 공식 문서로 한 번 더 확인하는 것이 안전하다.

## 레지스트리는 무엇을 저장하나

핵심은 **메타데이터만 저장한다**는 점이다. 서버 코드나 바이너리는 레지스트리에 올라가지 않는다. 코드는 npm, PyPI, 컨테이너 레지스트리 같은 기존 패키지 저장소에 두고, MCP Registry에는 "이 이름의 서버는 저 패키지를 이렇게 실행하면 된다"는 설명서(`server.json`)만 등록한다. 클라이언트나 서드파티 마켓플레이스는 이 목록을 읽어 설치 화면을 만든다.

그래서 등록 순서는 항상 같다. 먼저 패키지를 저장소에 발행하고, 그다음에 레지스트리에 설명서를 올린다.

## server.json 뼈대

아래는 npm 패키지로 배포한 stdio 서버를 가정한 최소 예시다. 이름·버전·패키지 값은 예시이며, `$schema` 주소는 공식 문서에서 현재 값을 확인해 넣는다.

```json
{
  "$schema": "<공식 문서에 적힌 현재 스키마 URL>",
  "name": "io.github.example/my-blog-server",
  "description": "블로그 글을 파일로 발행하는 MCP 서버",
  "version": "1.0.0",
  "packages": [
    {
      "registryType": "npm",
      "identifier": "@example/my-blog-server",
      "version": "1.0.0",
      "transport": { "type": "stdio" }
    }
  ]
}
```

주요 필드는 다음과 같다.

- `name`: `네임스페이스/이름` 형태의 고유 식별자. 역방향 도메인 스타일이다.
- `version`: 서버 자체의 버전. 새 릴리스를 올릴 때마다 올려야 한다.
- `packages`: 실제 설치 방법. 패키지 저장소 종류(`registryType`), 패키지 이름(`identifier`), 버전, 전송 방식(`transport`)을 적는다.
- 원격 서버라면 패키지 대신 접속 URL을 적는 `remotes` 항목을 쓴다.

필요한 환경 변수나 실행 인자가 있으면 해당 패키지 항목에 선언해 두어, 클라이언트가 사용자에게 무엇을 물어야 하는지 알 수 있게 한다.

## 네임스페이스 소유권 검증

`name`의 앞부분은 아무나 쓸 수 없다. 레지스트리는 그 네임스페이스가 정말 등록자의 것인지 확인한다. 대표적으로 두 가지 방식이 있다.

- GitHub 인증: `io.github.<사용자명>/...` 형태의 이름은 해당 GitHub 계정으로 로그인해야 등록할 수 있다.
- 도메인 인증: 직접 소유한 도메인을 쓰는 이름은 DNS 레코드 등으로 소유를 증명한다.

이 검증 덕분에 남의 이름을 가로채 가짜 서버를 올리는 일을 어느 정도 막는다. 다만 이름 검증이 코드의 안전성까지 보증하는 것은 아니다. 레지스트리에 올라 있다는 사실과 서버가 믿을 만하다는 사실은 별개다.

## 패키지 소유권 검증

네임스페이스와 별개로, 가리키는 패키지가 등록자의 것인지도 확인한다. 예를 들어 npm 패키지라면 `package.json`에 `server.json`의 `name`과 일치하는 값을 적어 두는 식으로 연결을 증명한다. 어떤 필드명을 쓰는지는 패키지 종류마다 다르므로 공식 가이드를 따른다. 이 연결이 없으면 남의 패키지를 자기 서버인 것처럼 등록할 수 있기 때문이다.

## 등록 흐름

공식 CLI `mcp-publisher`를 쓰는 흐름은 대략 이렇다.

```text
1. 패키지를 npm 등에 먼저 발행한다
2. mcp-publisher init            # server.json 초안 생성
3. server.json 편집              # name, version, packages 채우기
4. mcp-publisher login github    # 네임스페이스 소유 증명
5. mcp-publisher publish         # 레지스트리에 등록
```

세부 서브커맨드와 옵션은 버전에 따라 달라질 수 있으니 `mcp-publisher --help`로 확인한다. CI에서 릴리스마다 자동으로 `publish`를 돌리는 구성도 가능하다. 이때 `server.json`의 `version`과 패키지 버전을 함께 올리는 스크립트를 두면 둘이 어긋나는 사고를 줄인다.

## 정리

- 레지스트리는 코드가 아니라 설치 설명서를 저장한다.
- 패키지 발행이 먼저, 레지스트리 등록이 나중이다.
- 네임스페이스와 패키지, 두 단계의 소유권 검증을 통과해야 한다.
- 등록은 노출일 뿐 신뢰 보증이 아니므로, 쓰는 쪽은 버전 고정과 코드 확인을 병행해야 한다.
