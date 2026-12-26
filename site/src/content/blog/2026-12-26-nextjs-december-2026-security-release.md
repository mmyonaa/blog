---
title: "Next.js 12월 보안 릴리스 — 버전을 올리고, 미들웨어에 맡긴 권한 검사를 옮겨라"
pubDate: 2026-12-26T05:24:35Z
section: "security"
tags: ["nextjs", "server-actions", "xss", "서비스 거부", "middleware"]
description: "Next.js 16.5.2와 15.5.31이 고친 취약점 8건을 노출 조건별로 정리하고, 임시 조치와 Proxy(middleware) 정책 변화를 설명한다."
generated: "research-synthesis"
sources:
  - url: "https://nextjs.org/blog/december-2026-security-release"
    title: "December 2026 Security Release | Next.js"
  - url: "https://github.com/vercel/next.js/security/advisories/GHSA-4f2j-f7g9-g3gf"
    title: "GHSA-4f2j-f7g9-g3gf: Server Action 리다이렉트를 통한 플랫폼 자격증명 노출"
  - url: "https://github.com/vercel/next.js/security/advisories/GHSA-88fg-wmqf-r2vf"
    title: "GHSA-88fg-wmqf-r2vf: 스트리밍 Route Handler의 HEAD 요청 서비스 거부"
  - url: "https://github.com/vercel/next.js/security/advisories/GHSA-v7pf-f7p7-pj9g"
    title: "GHSA-v7pf-f7p7-pj9g: App Router Link prefetch XSS"
  - url: "https://www.digitalapplied.com/blog/nextjs-december-2026-security-release-16-5-2"
    title: "Next.js December Security Release: Five High-Severity Fixes (Digital Applied)"
---

Next.js가 2026년 12월 15일 보안 릴리스를 내고 취약점 8건(High 5건, Medium 3건)을 고쳤다. 패치 버전은 **16.5.2**와 **15.5.31**이다. 모든 앱이 8건 전부에 노출되는 것은 아니므로, 내 앱이 어떤 조건에 걸리는지부터 보자.

## 노출 조건으로 보는 8건

| 문제 | 등급 | 걸리는 조건 |
|---|---|---|
| 플랫폼 자격증명 유출 | High | Vercel 호스팅, Server Action의 리다이렉트가 앱 내부 경로를 거쳐 외부로 이어짐 |
| 빌드 산출물·암호화 키 노출 | High | `distDir`를 `public/` 같은 정적 제공 폴더 안에 둠 |
| HEAD 요청으로 메모리 고갈 | High | 스트리밍 Route Handler가 `GET`만 export |
| TIFF 이미지로 서비스 거부 | High | 공격자가 넣은 이미지를 Image Optimization이 처리 |
| 극단적 비율 PNG로 서비스 거부 | High | 위와 같음 |
| `Link` prefetch XSS | Medium | 사용자 입력이 `href`에 영향을 줌 |
| 중복 쿼리 파라미터로 인가 우회 | Medium | middleware가 쿼리 값으로 권한을 판단 |
| Turbopack 폰트 다운로드 가로채기 | Medium | 빌드 중 통신을 가로챌 위치와 인증서 능력이 있는 공격자 |

Digital Applied의 정리에 따르면 16.0.0~16.5.1은 8건 모두의 영향 범위에 들고, 자격증명 유출은 13.0.0부터 해당하지만 13·14 버전대에는 패치가 없다.

## 눈여겨볼 두 가지

**HEAD 요청 서비스 거부**는 놓치기 쉽다. Server-Sent Events처럼 응답을 계속 흘려보내는 핸들러에 인증 없는 `HEAD` 요청이 오면, 아무도 읽지 않는 데이터가 메모리에 쌓일 수 있다. 데이터를 만드는 쪽이 소비 여부와 상관없이 계속 생산할 때 문제가 된다. 당장 업그레이드하기 어렵다면 해당 `route.ts`에 본문 없는 `HEAD`를 추가한다.

```ts
export async function HEAD() {
  return new Response(null, { status: 200 });
}
```

**Link XSS**는 Medium이지만 방문자가 클릭하지 않고 페이지를 보기만 해도 성립한다. "돌아갈 주소" 파라미터나 사용자가 작성한 링크를 `href`에 그대로 넣는 화면이 대상이다. 앱 내부 경로인지 검증해야 한다. 참고로 Next.js 15에서는 `experimental.clientSegmentCache`를 켠 경우에만 해당한다.

## Proxy는 인가 경계가 아니다

개발을 배우는 입장에서 더 오래 남을 변화는 정책이다. Next.js는 이번부터 Proxy(이전의 middleware) 우회를 취약점으로 분류하지 않고 일반 버그로 처리한다. 권한 검사는 데이터에 가까운 곳, 즉 Server Components, Server Actions, Route Handlers, 데이터 접근 계층에서 하라는 것이다.

Proxy에서 비로그인 사용자를 미리 돌려보내는 것은 괜찮다. 다만 그것이 유일한 검사여서는 안 된다. 데이터를 읽고 쓰는 함수가 "이 사용자가 이 자원에 접근해도 되는가"를 직접 확인해야 한다.

## 점검 체크리스트

1. `package.json`의 범위가 아니라 실제 설치된 버전을 확인하고 올린다.

```bash
npm ls next
npm install next@16.5.2   # 15 버전대라면 next@15.5.31
```

2. 다시 빌드해 배포하고, 운영 중인 앱에 새 버전이 반영됐는지 확인한다.
3. 직접 호스팅하면서 이미지 업로드나 스트리밍을 쓰는 앱을 먼저 처리한다. 이미지 서비스 거부 2건은 업그레이드로 막는다.
4. Server Action의 `redirect()` 대상 경로가 다시 외부로 보내는지 살핀다.
5. `distDir`를 바꿨다면 정적 제공 폴더 밖인지 확인한다.
6. middleware에만 있는 권한 검사를 찾아 서버 로직에도 넣는다.

13·14 버전대를 쓰면서 Vercel에 배포한 앱은 메이저 업그레이드를 계획해야 할 수 있다. 오래전에 배포하고 손대지 않은 사이트나 사내 도구까지 목록에 넣어 확인하자.
