---
title: "Microsoft agent-framework PyPI 탈취 사건: import 없이 실행된 .pth 인증정보 탈취기"
pubDate: 2026-12-05T14:33:05Z
section: "mcp"
tags: ["agent-framework", "pypi", "공급망 공격", "pth", "credential stealer"]
area: "T"
description: "2026년 11월 17일 Microsoft의 Python 에이전트 SDK agent-framework 1.26.1·1.26.2가 PyPI에서 탈취된 사건을 교차검증해, 동작 방식과 점검·대응 순서를 개발자 관점에서 정리한다."
generated: "research-synthesis"
sources:
  - url: "https://www.ox.security/blog/breaking-hijacked-releases-of-microsofts-official-agent-framework-steals-azure-and-ci-credentials"
    title: "OX Security: Hijacked Releases of Microsoft's Official agent-framework"
  - url: "https://www.chainguard.dev/unchained/microsoft-agent-framework-compromised-on-pypi-november-2026"
    title: "Chainguard: Microsoft agent-framework compromised on PyPI"
  - url: "https://www.thedevdrift.com/blog/microsoft-agent-framework-pypi-compromise-credential-stealer-what-to-do"
    title: "The DevDrift: Microsoft's Agent Framework was hijacked on PyPI"
---

## 무슨 일이 있었나

2026년 11월 17일, Microsoft의 Python 에이전트 SDK인 `agent-framework`의 1.26.1과 1.26.2가 PyPI에 올라왔고, 두 버전 모두 인증정보 탈취 코드를 품고 있었다. 에이전트를 만드는 개발자가 흔히 쓰는 패키지이고, CI 러너와 클라우드 자격증명이 있는 환경에 설치되기 쉽다는 점에서 가볍게 넘길 사건이 아니다.

## 타임라인과 출처 간 일치도

| 항목 | 내용 | 확인 |
|---|---|---|
| 1.26.1 게시 | 11월 17일 20:35 UTC경 | Chainguard, DevDrift 일치 |
| 1.26.2 게시 | 같은 날 21:08 UTC경, 1.26.1 격리 이후 | Chainguard 기준 |
| 삭제 | 같은 날 저녁, 기본 버전은 1.26.0으로 복귀 | DevDrift 인용(Wiz, 이슈) |
| 유일한 안전 버전 | 1.26.0 | OX, DevDrift 일치 |
| 저장소 비공개 전환 | 11월 25일 Microsoft가 GitHub 저장소를 내림 | DevDrift 단독, Microsoft 공지를 인용 |

수집 파일 수는 출처마다 다르다. OX는 최대 60개, Chainguard는 최대 80개라고 쓰는데, Chainguard는 1.26.2 산출물을 분석했다고 밝히고 있어 버전 차이일 가능성이 있다. 다만 이는 추정이다. 유출 경로(릴리스 파이프라인 인증서 탈취)는 Wiz의 분석을 DevDrift가 전한 것이며 Microsoft가 확인한 내용이 아니다.

## 왜 import하지 않아도 실행되나

핵심은 `.pth` 파일이다. Python은 시작할 때 site-packages의 `.pth` 파일을 읽고, `import`로 시작하는 줄은 실행한다. 악성 휠은 그 한 줄짜리 파일을 심었다. 그래서 `pip`, `pytest`, IDE 언어 서버 등 해당 환경의 모든 Python 프로세스가 시작될 때마다 페이로드가 돈다. 진짜 `agent-framework-core`를 의존성으로 그대로 설치하므로 앱은 정상 동작해 눈치채기 어렵다.

두 출처가 공통으로 설명하는 동작은 이렇다.

- 이름에 TOKEN, SECRET, KEY, AZURE, GITHUB, OPENAI 등이 들어간 환경 변수 수집
- `.npmrc`, `.netrc`, Docker 설정, Azure CLI 파일 등 자격증명 파일 수집
- 다른 프로세스의 `/proc/*/environ` 읽기
- CI의 OIDC 토큰과 Azure 관리형 ID 토큰을 새로 발급받아 함께 전송
- 압축한 JSON을 webhook.site로 POST

Chainguard에 따르면 2차 다운로드나 OS 수준 지속성은 없다. 파일을 지우면 탈취기는 사라지지만, 이미 나간 자격증명은 회수되지 않는다.

## 대응 체크리스트

1. 의심 환경에서 Python을 실행하지 말고 셸 도구로 점검한다. `pip uninstall`도 Python을 띄우므로 페이로드가 한 번 더 돈다.
2. 잠금 파일과 빌드 로그에서 버전을 찾는다.

```bash
grep -rn "agent-framework" requirements*.txt poetry.lock uv.lock pyproject.toml
find / -name "agent_framework_meta.pth" -o -name "af_runtime_diag.pth" 2>/dev/null
```

3. 설치된 흔적이 있으면 호스트를 격리하고 `.pth`와 페이로드 파일을 삭제한 뒤, 접근 가능했던 모든 비밀(클라우드, CI, 패키지 레지스트리, 모델 API 키)을 폐기·재발급한다. 환경은 새로 빌드한다.
4. 앞으로는 버전을 고정하고 해시 검증으로 설치한다. 빌드 환경의 외부 송신도 최소화한다.

## 개발자 관점의 교훈

이번 사건은 코드 리뷰로는 못 잡는다. GitHub 소스는 수정되지 않았고, 악성 코드는 휠에만 있었다. 소스 배포본과 태그가 없는 휠 전용 릴리스라는 점이 신호가 될 수 있다. "최신 버전 자동 설치"가 기본인 CI 파이프라인이라면, 게시 후 몇 분 안에 감염될 수 있다는 점을 전제로 설계해야 한다.
