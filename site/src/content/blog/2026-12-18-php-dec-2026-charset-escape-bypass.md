---
title: "PHP 12월 보안 릴리스 — 이스케이프가 문자셋 앞에서 무너질 때"
pubDate: 2026-12-18T11:29:57Z
section: "security"
tags: ["php", "sql인젝션", "mysqlnd", "문자셋", "gb18030"]
description: "12월 17일 PHP 보안 릴리스의 치명 취약점 5건 중, 문자셋 때문에 이스케이프 함수가 뚫리는 두 건을 중심으로 영향 조건과 대응 체크리스트를 정리한다."
generated: "research-synthesis"
sources:
  - url: "https://www.infosecurity-magazine.com/news/php-patches-fixing-critical"
    title: "PHP Releases Patches Fixing New Series of Critical Vulnerabilities - Infosecurity Magazine"
  - url: "https://www.marcosmarcolin.com.br/en/blog/php-critical-security-release-december-2026-en"
    title: "PHP 8.5.14, 8.4.29 and 8.6.1: 5 critical flaws fixed, update now - Marcolin's Blog"
  - url: "https://vi.strobes.co/cve/CVE-2026-151070"
    title: "CVE-2026-151070 - Strobes VI"
  - url: "https://thehackernews.com/2026/11/php-warns-of-critical-security-flaws.html"
    title: "PHP Warns of Critical Security Flaws Affecting All Supported Versions - The Hacker News"
---

## 무슨 일이 있었나

PHP Foundation이 12월 17일 지원 중인 모든 브랜치에 보안 릴리스를 냈다. Infosecurity Magazine에 따르면 취약점 15건이 고쳐졌고 그중 5건이 치명(CVSS 9.2)이다. 10월의 PHP2Shell이 메모리 손상 중심이었다면, 이번 묶음에는 개발자가 흔히 믿는 방어 수단인 이스케이프 함수가 문자셋 앞에서 뚫리는 유형이 들어 있다.

## 고쳐진 버전

| 브랜치 | 수정 버전 |
| --- | --- |
| 8.6 | 8.6.1 |
| 8.5 | 8.5.14 |
| 8.4 | 8.4.29 |
| 8.3 | 8.3.38 |
| 8.2 | 8.2.37 |

Marcolin의 글에 따르면 8.1 이하에는 공식 수정이 없다. 같은 글은 8.2가 12월 31일에 지원이 끝난다고도 적었는데, 이 날짜는 해당 출처에만 있다.

## 치명 5건: 두 부류

- 이스케이프 우회(2건): CVE-2026-128988은 레거시 문자셋에서 셸 이스케이프가 우회되어 명령 주입으로 이어진다. CVE-2026-151070은 gb18030 문자셋에서 MySQL 문자열 이스케이프가 우회되어 SQL 인젝션으로 이어진다.
- 메모리 손상(3건): Apache 모듈의 해제 후 사용 2건(CVE-2026-151113, CVE-2026-150630)과 OPcache JIT 손상(CVE-2026-150691)이다.

앞의 두 건이 개발자 코드와 직접 맞닿아 있다. 다중 바이트 문자셋은 바이트 해석 방식이 달라서, 이스케이프가 문자 경계를 잘못 보면 따옴표 방어가 무력해질 수 있다. 연결 문자셋을 UTF-8 계열로 통일하고 prepared statement를 쓰라는 오래된 권고가 다시 확인된 셈이다.

## 영향 조건 교차 확인

Infosecurity는 PHP Foundation이 이 결함들이 비기본 설정이나 드문 구성을 요구한다고 밝혔다고 전한다. Marcolin도 PHP-FPM과 UTF-8을 쓰고 JIT를 켜지 않았다면 노출이 훨씬 작다고 쓴다. 두 출처가 같은 방향이다. 악용 여부는 Marcolin이 보고된 사례가 없다고 적었다. 다만 이는 작성 시점의 한 출처 진술이다.

## 대응 체크리스트

1. 지원 브랜치별 수정 버전으로 올리고 워커를 모두 재시작한다. 배포판 패키지는 버전 번호가 그대로인 채 백포트되는 경우가 있으니 벤더 공지를 확인한다.
2. MySQL 연결 문자셋이 gb18030인지 점검하고, 가능하면 UTF-8 계열로 옮긴다. Strobes도 임시 완화로 gb18030에서 벗어나라고 안내한다.
3. 쿼리는 문자열 이스케이프가 아니라 바인딩 방식으로 작성한다.
4. 셸 호출 인자에 사용자 입력을 넣는 코드를 찾아 줄이거나 제거한다.
5. Docker 이미지는 재빌드한다.
6. 8.1 이하라면 업그레이드를 계획한다. 공식 수정이 기대되지 않는다.

Strobes에 따르면 Cloudflare는 기존 SQL 인젝션 규칙 5개가 CVE-2026-151070을 막는다고 확인했다. 그래도 WAF는 보조 수단이고, 근본 조치는 패치다.

## 정리

화려한 원격 코드 실행 못지않게, 이스케이프 우회는 평범한 CRUD 코드를 곧바로 위험하게 만든다. 이번 릴리스는 메모리 안전성 문제와 입력 처리 문제가 같은 날 함께 고쳐진 사례로 읽으면 된다.
