---
title: "2026년 12월 패치 화요일 — 업데이트를 설치해도 닫히지 않는 제로데이 두 건"
pubDate: 2026-12-11T00:48:53Z
section: "security"
tags: ["Patch Tuesday", "exchange", "azure-api-management", "CVE-2026-145693", "cisa-kev"]
description: "12월 8일 Microsoft 정기 업데이트의 실제 공격 제로데이 둘은 모두 패치 설치로 끝나지 않는다. Exchange OWA는 완화책만, Azure API Management는 비밀값 교체가 남는다."
generated: "research-synthesis"
sources:
  - url: "https://tecadmin.net/december-2026-patch-tuesday/"
    title: "December 2026 Patch Tuesday: KB5135566, 4 Zero-Days, Exchange (TecAdmin)"
  - url: "https://www.smarttech247.com/threat-intel-reports/2026-12-09-microsoft-patch-tuesday-december-2026"
    title: "Microsoft Patch Tuesday December 2026 (Smarttech247)"
  - url: "https://www.splashtop.com/blog/patch-tuesday-december-2026"
    title: "December 2026 Patch Tuesday: Exchange and Azure zero-days (Splashtop)"
  - url: "https://cyberpress.org/microsoft-december-2026-patch-tuesday/"
    title: "Microsoft December 2026 Patch Tuesday Fixes Over 1,300 Flaws (Cyberpress)"
---

Microsoft의 2026년 12월 정기 보안 업데이트(12월 8일)는 규모로 화제가 됐지만, 실무에서 더 중요한 점은 따로 있다. 실제 공격에 쓰인 제로데이 두 건이 **둘 다 업데이트 설치로는 해결되지 않는다**는 것이다. 패치 적용률 보고서가 초록색이어도 이 두 건은 열려 있을 수 있다.

## 숫자는 출처마다 다르다

전체 CVE 수는 집계 방식에 따라 크게 갈린다. Tenable은 1,323건, BleepingComputer는 1,541건, CrowdStrike는 1,314건으로 셌고, Splashtop과 Cyberpress는 Microsoft 제품 기준 1,329건으로 적었다. 어느 쪽이든 1,300건을 넘는 대형 릴리스이고, Critical 등급은 대체로 105건 안팎으로 보고됐다. 제로데이는 네 건이다. 실제 공격에 쓰인 것이 둘, 패치 전에 세부 내용이 공개된 것이 둘이다.

## 공격받은 두 건이 특이한 이유

**CVE-2026-145693 — Exchange Server Outlook on the web(OWA)**
Microsoft는 스푸핑으로 분류했지만 실제로는 cross-site scripting이다. 인증 없는 공격자가 조작한 메일을 보내면, 수신자가 OWA에서 열 때 그 세션 안에서 스크립트가 실행된다. 공격자는 피해자 이름으로 메일을 읽거나 보낼 수 있다. CVSS 3.1 점수는 9.3이다. 온프레미스 Exchange Server Subscription Edition이 대상이고 Exchange Online은 해당하지 않는다.

문제는 **정식 보안 업데이트가 아직 없다**는 점이다. 지금 쓸 수 있는 것은 브라우저 Content Security Policy(CSP)로 스크립트 실행을 막는 임시 완화책뿐이다. CSP는 입력 처리 결함 자체를 고치지 않는다. 브라우저가 주입된 스크립트를 실행하지 못하게 막을 뿐이다. Splashtop은 이 완화책이 Internet Explorer나 Edge의 IE 모드로 연 OWA는 보호하지 못하고, 읽기 창의 인라인 이미지가 안 보일 수 있다고 정리했다. CISA는 이 취약점을 Known Exploited Vulnerabilities(KEV, 실제 악용이 확인된 취약점) 목록에 올렸다.

한편 Splashtop의 우선순위 목록은 "12월 Exchange SE 보안 업데이트 설치"를 다음 단계로 적었다. 반면 TecAdmin은 12월 10일 시점에도 이 CVE에는 완화책만 있다고 썼다. 출처끼리 어긋나는 부분이니, 설치한 빌드 번호만으로 보호 여부를 판단하지 말고 서버마다 완화책이 적용됐는지 직접 확인해야 한다.

**CVE-2026-139934 — Azure API Management Classic**
잘못된 권한 검사 때문에 인증 없는 공격자가 관리 작업을 할 수 있었다. 비밀값 관리도 그 관리 작업에 포함된다. CVSS 점수는 9.8이고, 실제로 API 자격 증명과 비밀값을 빼내는 데 쓰였다. Microsoft가 서비스 쪽에서 고쳤기 때문에 고객이 설치할 것은 없다. 하지만 이미 빠져나간 비밀값은 수정 뒤에도 유효하다. 서버가 고쳐졌다고 해서 탈취된 열쇠까지 무효가 되지는 않는다.

## 개발자 관점의 대응 체크리스트

| 대상 | 해야 할 일 | 패치 보고서에 드러나나 |
|---|---|---|
| Exchange SE(온프레미스) | Emergency Mitigation 서비스가 완화책을 적용했는지 확인. 인터넷이 안 되는 서버는 Exchange On-premises Mitigation Tool(EOMT)을 수동 실행 | X |
| Azure API Management Classic | APIM에 저장된 비밀값과 APIM이 참조하는 Key Vault 비밀값을 교체. 하류 서비스의 인증 로그 점검 | X |
| Entra Connect Sync | CVE-2026-20961 업데이트 설치 뒤 `InvalidHardMatch` 동기화 오류 확인 | O |
| IIS에서 도는 ASP.NET Framework 앱 | .NET Framework RCE(CVE-2026-142748, CVSS 9.8) 업데이트를 인터넷 노출 서버부터 적용 | O |

CVE-2026-142748에 대해 TecAdmin은 BleepingComputer를 인용해, HTTP 요청 하나로 인증 없이 IIS 서버에서 코드를 실행할 수 있고 대량 악용 시도가 관측됐다고 전했다. 이 내용은 한 출처 경로에서만 확인되므로 그 출처에 따른 정보로 다룬다. 다만 Splashtop도 이 취약점을 "exploitation more likely"로 분류했다.

## 정리

이번 달의 교훈은 "업데이트 설치 완료"와 "위험 해소"가 다른 상태라는 것이다. Cyberpress의 권고처럼 세 가지 결과를 따로 추적해야 한다.

- Exchange 호스트에 완화책이 적용됐는가
- 노출됐을 수 있는 Azure 자격 증명을 교체했는가
- 해당하는 12월 업데이트를 설치했는가

특히 API 키나 비밀값을 클라우드 서비스에 맡겨 둔 팀이라면, 공급자가 "고쳤다"고 발표한 뒤에도 교체 작업은 여전히 내 몫이라는 점을 기억해 두자.
