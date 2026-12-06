---
title: "포트 스캔 기법 — TCP 연결·SYN·스텔스 스캔은 응답으로 무엇을 판별하나"
pubDate: 2026-12-06T14:33:38Z
section: "boangisa"
tags: ["정보보안기사", "포트 스캔", "nmap", "SYN 스캔", "Xmas 스캔"]
area: "NSEC"
topicId: "port-scan-techniques"
description: "포트 스캔의 원리를 TCP 연결·SYN·FIN/NULL/Xmas·ACK·UDP 스캔별 응답 패턴으로 정리하고, 시험에 자주 나오는 구분 포인트를 짚는다."
---

## 정의

포트 스캔은 대상 호스트에 패킷을 보내고 돌아오는 응답(또는 무응답)을 보고 어떤 포트가 열려 있는지, 어떤 서비스가 대기 중인지 알아내는 정찰 기법이다. 공격 전 정보 수집 단계에 쓰이고, 관리자가 자기 시스템의 노출 면을 점검할 때도 쓴다. 핵심은 "포트 상태마다 TCP/IP 스택이 다르게 반응한다"는 점이다.

## 포트 상태의 판별 원리

- **open**: 서비스가 대기 중이라 연결 요청에 정상 응답한다.
- **closed**: 호스트는 살아 있지만 대기 중인 서비스가 없어 RST로 거절한다.
- **filtered**: 방화벽 등이 패킷을 버리거나 ICMP 오류로 막아 상태를 알 수 없다. 대개 무응답이다.

## 스캔 유형별 동작

### TCP Connect 스캔 (`nmap -sT`)

운영체제의 `connect()`를 호출해 3-way handshake를 끝까지 수행한다. SYN/ACK가 오면 open, RST가 오면 closed다. 특별한 권한이 필요 없지만 완전한 연결이 만들어지므로 대상 서비스 로그에 기록되기 쉽다.

### SYN 스캔 (half-open, `nmap -sS`)

SYN만 보내고 응답을 본다. SYN/ACK가 오면 open이며, 연결을 완성하지 않고 RST를 보내 끊는다. RST가 오면 closed다. 연결이 맺어지지 않아 애플리케이션 로그에 덜 남지만, 방화벽·IDS에는 탐지될 수 있다. raw 패킷을 만들어야 하므로 보통 관리자 권한이 필요하다.

### 스텔스 스캔: FIN·NULL·Xmas

SYN 없이 비정상 플래그 조합을 보낸다.

| 스캔 | 플래그 | nmap 옵션 |
|---|---|---|
| FIN | FIN | `-sF` |
| NULL | 플래그 없음 | `-sN` |
| Xmas | FIN, PSH, URG | `-sX` |

RFC 793의 규칙을 이용한다. 닫힌 포트는 RST로 답하고, 열린 포트는 아무 응답도 하지 않는다. 즉 **무응답이 open(또는 filtered)** 이고 RST가 closed다. 단, 이 규칙을 따르지 않고 포트 상태와 무관하게 RST를 보내는 운영체제(대표적으로 Windows 계열)에는 결과가 의미 없다. 상태 추적(stateful) 방화벽은 연결 맥락이 없는 이런 패킷을 차단하기도 한다.

### ACK 스캔 (`nmap -sA`)

ACK 패킷을 보내 열림 여부가 아니라 **방화벽 규칙**을 파악한다. RST가 돌아오면 패킷이 방화벽을 통과한 것(unfiltered), 무응답이거나 ICMP 오류면 필터링 중이다. 상태 비저장 필터인지 확인하는 용도로 자주 언급된다.

### UDP 스캔 (`nmap -sU`)

UDP는 핸드셰이크가 없어서 닫힌 포트가 **ICMP Port Unreachable**을 돌려주는 것에 의존한다. 응답이 없으면 open 또는 filtered로 구분이 어렵고, ICMP 응답 속도 제한 때문에 느리다.

## 시험에 자주 나오는 포인트

- SYN 스캔이 half-open, 또는 반개방 스캔이라 불리는 이유: 3-way handshake를 완성하지 않는다.
- FIN·NULL·Xmas 스캔에서 **open은 무응답, closed는 RST**. SYN 스캔과 응답 해석이 반대로 보이니 헷갈리지 않게 정리해 둔다.
- Xmas 스캔의 플래그는 FIN·PSH·URG 세 개다.
- UDP 스캔의 closed 판별 근거는 ICMP Port Unreachable이다.
- 대응: 불필요한 포트 닫기, 방화벽의 기본 차단 정책, IDS의 단시간 다수 포트 접속 탐지, 상태 추적 필터링.
- 사용 도구는 nmap이 대표적이며 스캔 유형과 옵션을 짝지어 묻는 문제가 나온다.
