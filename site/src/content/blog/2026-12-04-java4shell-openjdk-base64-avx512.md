---
title: "Java4Shell: JDK의 Base64 디코더 한 줄이 서비스 전체를 위험하게 만든 이유"
pubDate: 2026-12-04T06:08:33Z
section: "security"
tags: ["java4shell", "openjdk", "cve-2026-114938", "base64", "avx-512"]
description: "2026년 11월 17일 공개된 OpenJDK Base64 디코더 취약점 Java4Shell을 여러 출처로 교차검증해, 영향 조건과 임시 완화, 점검 순서를 개발자 관점에서 정리한다."
generated: "research-synthesis"
sources:
  - url: "https://access.redhat.com/security/vulnerabilities/RHSB-2026-018"
    title: "Red Hat RHSB-2026-018: OpenJDK (CVE-2026-114938) java4shell"
  - url: "https://securitylabs.datadoghq.com/articles/java4shell-remote-code-execution-in-openjdk-cve-2026-114938"
    title: "Datadog Security Labs: Java4Shell: Remote Code Execution in OpenJDK"
  - url: "https://www.crowdstrike.com/en-us/blog/crowdstrike-helps-protect-against-java4shell-cve-2026-114938"
    title: "CrowdStrike: Java4Shell (CVE-2026-114938) Detects Exposure and Post-Exploitation Activity"
  - url: "https://treeinspired.com/blog/november-2026-flaws-and-ai-attacks"
    title: "Patches are now attack plans: the November flaws and AI that exploits on its own"
---

2026년 11월 17일, OpenJDK의 `java.util.Base64` 디코더에서 메모리 손상 취약점(CVE-2026-114938, 별칭 Java4Shell)이 공개되고 같은 날 Oracle과 OpenJDK가 수정판을 냈다. 웹 애플리케이션은 인증 헤더, 토큰, SAML 메시지처럼 로그인 전에 Base64를 디코딩하는 일이 흔해서, 애플리케이션 코드가 멀쩡해도 런타임 때문에 노출될 수 있다는 점이 핵심이다.

## 무엇이 잘못됐나

x86-64 CPU 중 AVX-512 VBMI 명령어를 지원하는 환경에서 JVM은 Base64 디코딩에 가속 경로(intrinsic)를 쓴다. Datadog 분석에 따르면 이 경로는 끝부분에 잘못된 패딩(`=`)이 붙은 입력에서 출력 길이를 음수로 계산하고, 그 결과 출력 버퍼 바깥에 쓰기가 일어난다. 이후 Java 코드가 `IllegalArgumentException`을 던져도 이미 손상된 메모리는 복구되지 않는다.

## 출처별 평가가 갈리는 부분

| 항목 | 내용 |
| --- | --- |
| 영향 버전 | 17.0.6 이상의 17, 21, 25, 27 계열 (Datadog, CrowdStrike, Red Hat 일치). Java 8·11 표준 빌드는 제외 |
| 수정 버전 | 17.0.21.1, 21.0.13.1, 25.0.5.1, 27.0.1.1 (Datadog, CrowdStrike 일치) |
| 하드웨어 | AVX-512 VBMI 지원 x86-64만 해당. ARM64는 영향 없음 |
| 심각도 | Oracle CVSS 3.1 8.1, CVSS 4.0 9.2, Red Hat 3.0 9.8 (CrowdStrike 기준) |
| 실제 영향 | 서비스 거부가 가장 현실적. 코드 실행은 앱·힙 배치별로 추가 작업이 필요 (Datadog, CrowdStrike) |

한 출처만 전하는 내용도 있다. 한 보안 업체 블로그는 발견자인 Calif가 Keycloak, Jira, Confluence 등에서 인증 전 코드 실행을 시연했다고 전한다. 반면 Datadog과 CrowdStrike는 범용 익스플로잇이 없고 쓰기 크기도 제한적이라며 신중하다. 점수와 실현 난이도는 서로 다르게 읽힌다. 안전한 대응은 둘 중 낙관적인 쪽을 믿지 않는 것이다.

## 개발자가 확인할 순서

1. 런타임 버전: `java -version`으로 위 범위인지 본다. 컨테이너 이미지와 제품에 번들된 JDK도 포함한다.
2. CPU: Red Hat 안내처럼 `/proc/cpuinfo`의 flags에 `avx512vbmi`가 있는지 확인한다. 클라우드 인스턴스 세대에 따라 다르다.
3. 코드 경로: Datadog에 따르면 `Base64.getDecoder()`와 `getUrlDecoder()`는 가속 경로를 타고, `getMimeDecoder()`는 우회한다.
4. 수정판 적용 후 프로세스를 재시작한다. 컨테이너는 베이스 이미지를 갱신한 뒤 애플리케이션 이미지를 다시 빌드한다.

즉시 패치가 어렵다면 Red Hat과 Datadog 모두 JVM 시작 옵션으로 `-XX:-UseBASE64Intrinsics`(Base64 가속만 끔)를 권한다. `-XX:UseAVX=2`도 가능하지만 다른 AVX-512 최적화까지 꺼지고, ARM64 JVM은 이 옵션을 몰라 기동에 실패할 수 있으니 x86 배포에만 쓴다. 적용 확인은 환경 변수가 아니라 실행 중인 JVM에서 한다.

```text
jcmd <pid> VM.flags -all | grep UseBASE64Intrinsics
```

출력이 `UseBASE64Intrinsics = false`면 적용된 것이다.

## 정리

표준 라이브러리의 성능 최적화 코드도 공격 표면이 된다. 이번 사건에서 실무적으로 남는 교훈은 "내 서비스가 어떤 JDK 빌드를 어떤 CPU에서 돌리는가"를 즉시 답할 수 있어야 한다는 것이다.
