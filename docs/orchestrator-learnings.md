# 오케스트레이터 학습 기록 (#43)

매 자동 발행 실행의 관측치를 래퍼(scripts/daily-post.sh)가 한 줄씩 누적한다.
목적: 몇 주치를 모아 프롬프트·훅 규칙 개선의 근거로 쓴다 (knowledge compounding).
비용은 구독 차감이라 실지출 0 — 상당액 표기다.
실패 실행의 사유는 Actions 로그에 한 줄로 찍힌다(결과 JSON의 `.result`). 전체 JSON은 아티팩트 참조.

## 사고 기록

- **2026-09-17 — OAuth 토큰 revoke로 발행 실패.** `CLAUDE_CODE_OAUTH_TOKEN`(2026-08-10 발급)이
  약 5주 만에 폐기돼 `claude -p`가 매 시도 ~2초 만에 401로 죽었다(비용 0 · 1턴). 당시 래퍼는
  사유를 삼키고 "새 글 파일이 생기지 않음"만 남겨서, 원인 판별에 결과 JSON 아티팩트 다운로드가
  필요했다. 재발급·시크릿 갱신 후 재실행으로 복구. 이후 래퍼가 (1) 실패 사유를 로그에 찍고
  (2) 401이면 남은 시도를 태우지 않고 즉시 중단하도록 고쳤다.

## 실행 기록

| 날짜 | 결과 | 섹션 | 시도 | 비용($) | 턴 | 시간(ms) | 거부 | 파일 |
|---|---|---|---|---|---|---|---|---|
| 2026-08-10 | 성공 | mcp | 1/3 | 3.449 | 17 | 241060 | 1 | 2026-08-10-agent-sdk-orchestrator.md |
| 2026-08-10 | 성공 | jeongcheogi | 1/3 | 0.6580125 | 9 | 130965 | 2 | 2026-08-10-page-replacement.md |
| 2026-08-11 | 성공 | jeongcheogi | 1/3 | 0.41827070000000005 | 6 | 48690 | 0 | 2026-08-11-hash-digital-signature.md |
| 2026-08-12 | 성공 | security | 1/3 | 0.47455059999999993 | 7 | 79263 | 0 | 2026-08-12-mcp-tool-command-injection.md |
| 2026-08-13 | 성공 | mcp | 1/3 | 1.3181676 | 29 | 211970 | 6 | 2026-08-13-mcp-sampling.md |
| 2026-08-14 | 성공 | jeongcheogi | 1/3 | 0.6281705999999999 | 9 | 106328 | 1 | 2026-08-14-db-keys.md |
| 2026-08-15 | 성공 | security | 1/3 | 0.6916110999999999 | 8 | 155355 | 3 | 2026-08-15-mcp-tool-ssrf.md |
| 2026-08-15 | 성공 | security | 1/3 | 1.3674793 | 19 | 267137 | 6 | 2026-08-15-react2shell-rsc-rce.md |
| 2026-08-16 | 성공 | mcp | 1/3 | 0.4900865 | 9 | 62655 | 0 | 2026-08-16-mcp-tool-annotations.md |
| 2026-08-16 | 성공 | mcp-trend | 1/3 | 1.3253842 | 17 | 231296 | 6 | 2026-08-16-mcp-2026-07-28-stateless-spec.md |
| 2026-08-17 | 성공 | jeongcheogi | 1/3 | 0.8619245999999999 | 13 | 149223 | 1 | 2026-08-17-http-status-codes.md |
| 2026-08-18 | 성공 | security | 1/3 | 1.0312062000000002 | 12 | 127767 | 0 | 2026-08-18-ghostapproval-symlink-ai-coding-agents.md |
| 2026-08-19 | 성공 | mcp-trend | 1/3 | 1.3557382 | 20 | 219491 | 2 | 2026-08-19-mcp-apps-interactive-ui.md |
| 2026-08-20 | 성공 | mcp | 1/3 | 1.0297361999999999 | 16 | 201999 | 8 | 2026-08-20-mcp-elicitation-server-user-input.md |
| 2026-08-21 | 성공 | jeongcheogi | 1/3 | 0.6087494 | 8 | 103538 | 1 | 2026-08-21-relational-algebra.md |
| 2026-08-22 | 성공 | security | 1/3 | 1.0412578 | 19 | 273772 | 4 | 2026-08-22-libssh2-cve-2026-55200.md |
| 2026-08-23 | 성공 | mcp-trend | 1/3 | 0.649709 | 11 | 151063 | 1 | 2026-08-23-dns-aid-mcp-agent-discovery.md |
| 2026-08-24 | 성공 | mcp | 1/3 | 0.7999538 | 25 | 171395 | 4 | 2026-08-24-mcp-logging-capability.md |
| 2026-08-25 | 성공 | jeongcheogi | 1/3 | 0.45742140000000003 | 8 | 118076 | 2 | 2026-08-25-sorting-algorithms-comparison.md |
| 2026-08-26 | 성공 | security | 1/3 | 0.9420052000000002 | 22 | 249253 | 7 | 2026-08-26-entra-id-cve-2026-69836.md |
| 2026-08-27 | 성공 | mcp-trend | 1/3 | 0.7660992 | 19 | 145108 | 1 | 2026-08-27-claude-skills-api-ga.md |
| 2026-08-28 | 성공 | mcp | 1/3 | 0.478737 | 9 | 125463 | 4 | 2026-08-28-mcp-tool-structured-output.md |
| 2026-08-29 | 성공 | jeongcheogi | 1/3 | 0.4685164 | 8 | 121426 | 2 | 2026-08-29-binary-tree-traversal.md |
| 2026-08-30 | 성공 | security | 1/3 | 0.655626 | 15 | 161995 | 3 | 2026-08-30-chaindrop-npm-supply-chain-worm.md |
| 2026-08-31 | 성공 | mcp-trend | 1/3 | 0.7236319999999999 | 21 | 201925 | 6 | 2026-08-31-model-hardware-standard.md |
| 2026-09-01 | 성공 | boangisa | 1/3 | 0.35455760000000003 | 13 | 130485 | 4 | 2026-09-01-sql-injection.md |
| 2026-09-02 | 성공 | mcp | 1/3 | 0.6006558000000001 | 16 | 222026 | 4 | 2026-09-02-mcp-resource-vs-tool.md |
| 2026-09-03 | 성공 | jeongcheogi | 1/3 | 0.5181376 | 20 | 206055 | 9 | 2026-09-03-graph-traversal-bfs-dfs.md |
| 2026-09-04 | 성공 | security | 1/3 | 0.47942019999999996 | 14 | 90118 | 1 | 2026-09-04-jfrog-artifactory-auth-bypass-cve-2026-82329.md |
| 2026-09-05 | 성공 | mcp-trend | 1/3 | 0.6928356 | 20 | 168044 | 2 | 2026-09-05-agent-plugins-1-0.md |
| 2026-09-06 | 성공 | boangisa | 1/3 | 0.3213344 | 11 | 119250 | 3 | 2026-09-06-block-cipher-modes.md |
| 2026-09-07 | 성공 | mcp | 3/3 | 0.505789 | 14 | 157619 | 5 | 2026-09-07-mcp-prompts.md |
| 2026-09-08 | 성공 | jeongcheogi | 1/3 | 0.625788 | 19 | 175329 | 6 | 2026-09-08-process-synchronization.md |
| 2026-09-09 | 성공 | security | 1/3 | 0.6461198000000001 | 15 | 164761 | 1 | 2026-09-09-vscode-github-dev-oauth-token-theft.md |
| 2026-09-10 | 성공 | mcp-trend | 1/3 | 1.0181772000000002 | 24 | 263046 | 6 | 2026-09-10-superpowers-claude-code-skill-growth.md |
| 2026-09-11 | 성공 | boangisa | 1/3 | 0.5098474000000001 | 15 | 114129 | 2 | 2026-09-11-risk-management.md |
| 2026-09-12 | 성공 | mcp | 1/3 | 0.6681846000000001 | 23 | 170655 | 3 | 2026-09-12-mcp-completions-capability.md |
| 2026-09-13 | 성공 | jeongcheogi | 1/3 | 0.6280926 | 21 | 194522 | 9 | 2026-09-13-uml-diagrams.md |
| 2026-09-14 | 성공 | security | 2/3 | 0.7812552000000001 | 17 | 206246 | 3 | 2026-09-14-patch-tuesday-september-2026-zero-days.md |
| 2026-09-15 | 성공 | mcp-trend | 1/3 | 0.8491746 | 25 | 204093 | 7 | 2026-09-15-compose-hot-reload-mcp-agent.md |
| 2026-09-16 | 성공 | boangisa | 1/3 | 0.28147700000000003 | 10 | 79152 | 2 | 2026-09-16-rsa-diffie-hellman.md |
| 2026-09-17 | 실패 | mcp | 3/3 | 0 | 1 | 1923 | 0 | - |
| 2026-09-17 | 성공 | mcp | 1/3 | 0.9649152000000002 | 31 | 310569 | 6 | 2026-09-17-mcp-pagination-cursor.md |
| 2026-09-18 | 성공 | jeongcheogi | 1/3 | 0.4048608 | 13 | 98445 | 4 | 2026-09-18-db-normalization.md |
| 2026-09-19 | 성공 | security | 1/3 | 1.5327969999999997 | 34 | 445302 | 3 | 2026-09-19-chrome-v8-zero-day-cve-2026-87491.md |
| 2026-09-20 | 성공 | mcp-trend | 1/3 | 0.7892608000000001 | 15 | 282567 | 3 | 2026-09-20-paper2agent-research-paper-mcp-server.md |
| 2026-09-21 | 성공 | boangisa | 1/3 | 0.3370248 | 8 | 76992 | 2 | 2026-09-21-windows-auth-sam-lsa.md |
| 2026-09-22 | 성공 | mcp | 1/3 | 0.9486340000000001 | 31 | 228673 | 9 | 2026-09-22-mcp-roots-workspace-boundary.md |
| 2026-09-23 | 성공 | jeongcheogi | 1/3 | 0.39740960000000003 | 12 | 84241 | 3 | 2026-09-23-virtual-memory-page-replacement.md |
| 2026-09-24 | 성공 | security | 1/3 | 0.8457290000000002 | 24 | 222619 | 8 | 2026-09-24-gitlab-cve-2026-85706-path-traversal.md |
| 2026-09-25 | 성공 | mcp-trend | 1/3 | 0.8361595999999999 | 23 | 160949 | 3 | 2026-09-25-claude-code-agents-md.md |
| 2026-09-26 | 성공 | boangisa | 1/3 | 0.169091 | 5 | 57496 | 0 | 2026-09-26-ddos-attack-types.md |
| 2026-09-27 | 성공 | mcp | 1/3 | 0.6643092 | 23 | 161736 | 3 | 2026-09-27-mcp-sampling-capability.md |
| 2026-09-28 | 성공 | jeongcheogi | 1/3 | 0.9618321999999998 | 30 | 251419 | 13 | 2026-09-28-software-cost-estimation-cocomo.md |
| 2026-09-29 | 성공 | security | 1/3 | 0.26269400000000004 | 13 | 45874 | 0 | 2026-09-29-protobufjs-schema-code-execution.md |
| 2026-09-30 | 성공 | mcp-trend | 1/3 | 0.44024399999999997 | 17 | 61463 | 0 | 2026-09-30-block-buzz-agent-identity-workspace.md |
| 2026-10-01 | 성공 | boangisa | 1/3 | 0.12198999999999999 | 5 | 23081 | 0 | 2026-10-01-xss-vs-csrf.md |
| 2026-10-02 | 실패 | mcp | 3/3 | 0 | 1 | 270 | 0 | - |
| 2026-10-03 | 실패 | jeongcheogi | 3/3 | 0 | 1 | 282 | 0 | - |
| 2026-10-04 | 성공 | security | 1/3 | 0.25379979999999996 | 10 | 41223 | 0 | 2026-10-04-tanstack-npm-pwn-request-cache-poisoning.md |
| 2026-10-05 | 성공 | mcp-trend | 1/3 | 0.2693244 | 12 | 51393 | 0 | 2026-10-05-uber-mcp-gateway-registry-discovery.md |
| 2026-10-06 | 성공 | boangisa | 1/3 | 0.1181384 | 5 | 20474 | 0 | 2026-10-06-buffer-overflow.md |
| 2026-10-07 | 성공 | mcp | 1/3 | 0.14487860000000002 | 7 | 27969 | 0 | 2026-10-07-mcp-progress-and-cancellation.md |
| 2026-10-08 | 성공 | jeongcheogi | 1/3 | 0.1340074 | 6 | 28854 | 0 | 2026-10-08-disk-scheduling.md |
| 2026-10-09 | 성공 | security | 1/3 | 0.32308279999999995 | 12 | 46647 | 0 | 2026-10-09-atlassian-cve-2026-21589-webresource-path-traversal.md |
| 2026-10-10 | 성공 | mcp-trend | 1/3 | 0.41021119999999994 | 18 | 54291 | 0 | 2026-10-10-mcp-clean-scan-cosai-assurance-levels.md |
| 2026-10-11 | 성공 | boangisa | 1/3 | 0.1151584 | 5 | 24450 | 0 | 2026-10-11-firewall-ids-ips-waf.md |
| 2026-10-12 | 성공 | mcp | 1/3 | 0.1280231 | 8 | 34698 | 0 | 2026-10-12-mcp-resource-templates.md |
| 2026-10-13 | 실패 | jeongcheogi | 3/3 | 0 | 1 | 369 | 0 | - |
| 2026-10-15 | 실패 | mcp-trend | 3/3 | 0 | 1 | 482 | 0 | - |
| 2026-10-18 | 성공 | jeongcheogi | 1/3 | 0.11475439999999999 | 5 | 22866 | 0 | 2026-10-18-network-devices.md |
| 2026-10-19 | 성공 | security | 1/3 | 0.3114668 | 13 | 59966 | 1 | 2026-10-19-gitlab-ai-gateway-template-sandbox-escape.md |
| 2026-10-20 | 성공 | mcp-trend | 1/3 | 0.3225948 | 16 | 82091 | 1 | 2026-10-20-rea-reverse-engineering-mcp-server.md |
| 2026-10-21 | 성공 | boangisa | 1/3 | 0.1133183 | 5 | 23470 | 0 | 2026-10-21-malware-types.md |
| 2026-10-23 | 성공 | security | 1/3 | 0.3219042 | 14 | 69735 | 0 | 2026-10-23-php2shell-php-core-rce-cve-2026-109618.md |
| 2026-10-24 | 성공 | mcp-trend | 1/3 | 0.28536910000000004 | 12 | 41766 | 0 | 2026-10-24-azure-mcp-server-3-0-upgrade-checklist.md |
| 2026-10-25 | 성공 | boangisa | 1/3 | 0.11309530000000001 | 5 | 21281 | 0 | 2026-10-25-isms-p.md |
| 2026-10-26 | 성공 | bigdata | 1/3 | 0.109642 | 5 | 22264 | 0 | 2026-10-26-confusion-matrix-metrics.md |
| 2026-10-27 | 성공 | mcp | 1/3 | 0.1193296 | 5 | 33067 | 0 | 2026-10-27-mcp-inspector-debugging.md |
| 2026-10-28 | 성공 | jeongcheogi | 1/3 | 0.11342540000000001 | 5 | 34320 | 0 | 2026-10-28-sql-join-types.md |
| 2026-10-29 | 성공 | security | 1/3 | 0.25725869999999995 | 11 | 47429 | 1 | 2026-10-29-php2shell-php-rce-embargo.md |
| 2026-10-30 | 성공 | mcp-trend | 1/3 | 0.21355690000000002 | 13 | 54306 | 0 | 2026-10-30-github-verified-mcp-copilot-connectors.md |
| 2026-10-31 | 성공 | boangisa | 1/3 | 0.111278 | 5 | 21946 | 0 | 2026-10-31-vpn-ipsec-ssl.md |
| 2026-11-01 | 성공 | bigdata | 1/3 | 0.1051457 | 5 | 21920 | 0 | 2026-11-01-missing-value-handling.md |
| 2026-11-02 | 성공 | mcp | 1/3 | 0.1135342 | 5 | 37597 | 0 | 2026-11-02-mcp-server-unit-testing.md |
| 2026-11-03 | 성공 | jeongcheogi | 1/3 | 0.1135567 | 5 | 33398 | 0 | 2026-11-03-requirements-engineering.md |
| 2026-11-04 | 성공 | security | 1/3 | 0.23403569999999999 | 9 | 39969 | 0 | 2026-11-04-node2shell-brotli-rce.md |
| 2026-11-05 | 성공 | mcp-trend | 1/3 | 0.5032247000000001 | 20 | 93767 | 1 | 2026-11-05-claude-code-dynamic-workflows.md |
| 2026-11-06 | 성공 | boangisa | 1/3 | 0.11129399999999999 | 5 | 29007 | 0 | 2026-11-06-file-upload-vuln.md |
| 2026-11-07 | 성공 | bigdata | 1/3 | 0.1094282 | 5 | 18818 | 0 | 2026-11-07-linear-regression-assumptions.md |
| 2026-11-08 | 성공 | mcp | 1/3 | 0.11036740000000002 | 5 | 21578 | 0 | 2026-11-08-mcp-meta-field.md |
| 2026-11-09 | 성공 | bigdata | 1/3 | 0.1125023 | 5 | 28854 | 0 | 2026-11-09-outlier-detection.md |
| 2026-11-10 | 성공 | algo | 1/3 | 0.11842180000000001 | 5 | 23744 | 0 | 2026-11-10-dijkstra.md |
| 2026-11-11 | 성공 | mcp | 1/3 | 0.1147151 | 5 | 25528 | 0 | 2026-11-11-remote-mcp-deploy.md |
| 2026-11-12 | 성공 | jeongcheogi | 1/3 | 0.11995910000000001 | 6 | 39892 | 0 | 2026-11-12-memory-allocation-fragmentation.md |
| 2026-11-13 | 성공 | security | 1/3 | 0.36512269999999997 | 16 | 48548 | 3 | 2026-11-13-npm-12-install-scripts-off-by-default.md |
| 2026-11-14 | 성공 | mcp-trend | 1/3 | 0.289916 | 14 | 41980 | 0 | 2026-11-14-aaif-agent-skills-donation-ten-projects.md |
| 2026-11-15 | 성공 | boangisa | 1/3 | 0.11877510000000001 | 5 | 23736 | 0 | 2026-11-15-system-log-audit.md |
| 2026-11-16 | 성공 | bigdata | 1/3 | 0.1186357 | 6 | 23429 | 0 | 2026-11-16-roc-curve-auc.md |
| 2026-11-17 | 성공 | algo | 1/3 | 0.1165985 | 5 | 22790 | 0 | 2026-11-17-two-pointers.md |
| 2026-11-18 | 성공 | mcp | 1/3 | 0.11025029999999998 | 5 | 20085 | 0 | 2026-11-18-mcp-server-icons.md |
| 2026-11-19 | 성공 | jeongcheogi | 1/3 | 0.1175196 | 5 | 21689 | 0 | 2026-11-19-routing-protocols.md |
| 2026-11-20 | 성공 | security | 1/3 | 0.24096430000000002 | 13 | 40761 | 1 | 2026-11-20-outlook-ntlm-leak-cve-2026-124194.md |
| 2026-11-21 | 성공 | mcp-trend | 1/3 | 0.3687877 | 12 | 36993 | 0 | 2026-11-21-pin-mcp-server-versions.md |
| 2026-11-22 | 성공 | boangisa | 1/3 | 0.1151741 | 5 | 20913 | 0 | 2026-11-22-user-auth-otp.md |
| 2026-11-23 | 실패 | bigdata | 1/3 | 0 | 1 | 1946 | 0 | - |
| 2026-11-24 | 실패 | algo | 1/3 | 0 | 1 | 1945 | 0 | - |
| 2026-11-26 | 실패 | jeongcheogi | 1/3 | 0 | 1 | 2029 | 0 | - |
| 2026-11-27 | 실패 | security | 1/3 | 0 | 1 | 2026 | 0 | - |
| 2026-11-28 | 실패 | mcp-trend | 1/3 | 0 | 1 | 2073 | 0 | - |
| 2026-11-29 | 실패 | boangisa | 1/3 | 0 | 1 | 1818 | 0 | - |
| 2026-11-30 | 실패 | bigdata | 1/3 | 0 | 1 | 1855 | 0 | - |
| 2026-11-30 | 성공 | bigdata | 1/3 | 0.11579149999999999 | 5 | 21988 | 0 | 2026-11-30-analysis-task-topdown-bottomup.md |
| 2026-12-02 | 성공 | mcp | 1/3 | 0.12062339999999999 | 5 | 23984 | 0 | 2026-12-02-mcp-registry-publish.md |
| 2026-12-03 | 성공 | jeongcheogi | 1/3 | 0.1174703 | 5 | 21288 | 0 | 2026-12-03-secure-coding-guide.md |
| 2026-12-04 | 성공 | security | 1/3 | 0.27740159999999997 | 11 | 36757 | 0 | 2026-12-04-java4shell-openjdk-base64-avx512.md |
| 2026-12-05 | 성공 | mcp-trend | 1/3 | 0.3184707 | 17 | 51066 | 2 | 2026-12-05-agent-framework-pypi-hijack-pth-stealer.md |
| 2026-12-06 | 성공 | boangisa | 1/3 | 0.1176124 | 5 | 21557 | 0 | 2026-12-06-port-scan-techniques.md |
| 2026-12-07 | 성공 | bigdata | 1/3 | 0.1104116 | 5 | 19484 | 0 | 2026-12-07-pca-dimension-reduction.md |
| 2026-12-08 | 성공 | algo | 1/3 | 0.1138718 | 5 | 21132 | 0 | 2026-12-08-knapsack.md |
| 2026-12-09 | 성공 | mcp | 1/3 | 0.1608145 | 10 | 33220 | 0 | 2026-12-09-mcp-extensions-negotiation.md |
| 2026-12-10 | 성공 | jeongcheogi | 1/3 | 0.1125126 | 5 | 20002 | 0 | 2026-12-10-configuration-management.md |
| 2026-12-11 | 실패 | security | 1/3 | 0 | 1 | 1923 | 0 | - |
| 2026-12-12 | 실패 | security | 1/3 | 0 | 1 | 1785 | 0 | - |
| 2026-12-13 | 실패 | security | 1/3 | 0 | 1 | 2040 | 0 | - |
| 2026-12-14 | 실패 | security | 1/3 | 0 | 1 | 1808 | 0 | - |
| 2026-12-16 | 성공 | mcp | 1/3 | 0.18119000000000002 | 8 | 40423 | 1 | 2026-12-16-mcp-tasks-extension.md |
| 2026-12-17 | 성공 | jeongcheogi | 1/3 | 0.11689279999999999 | 5 | 21347 | 0 | 2026-12-17-file-system-structure.md |
| 2026-12-18 | 성공 | security | 1/3 | 0.27220150000000004 | 17 | 47661 | 0 | 2026-12-18-php-dec-2026-charset-escape-bypass.md |
| 2026-12-19 | 성공 | mcp-trend | 1/3 | 0.36918229999999996 | 24 | 63141 | 1 | 2026-12-19-skills-over-mcp-beta.md |
| 2026-12-20 | 성공 | boangisa | 1/3 | 0.11228319999999999 | 5 | 19046 | 0 | 2026-12-20-session-hijacking.md |
| 2026-12-21 | 성공 | bigdata | 1/3 | 0.116279 | 5 | 18645 | 0 | 2026-12-21-regression-eval-metrics.md |
| 2026-12-22 | 성공 | algo | 1/3 | 0.15926140000000003 | 8 | 29898 | 2 | 2026-12-22-hash-table.md |
| 2026-12-23 | 성공 | mcp | 1/3 | 0.24872339999999998 | 14 | 48589 | 4 | 2026-12-23-agent-loop-tool-use.md |
| 2026-12-24 | 성공 | bigdata | 1/3 | 0.1343958 | 5 | 20396 | 0 | 2026-12-24-feature-scaling.md |
| 2026-12-25 | 성공 | boangisa | 1/3 | 0.1389652 | 5 | 25453 | 0 | 2026-12-25-personal-info-act.md |
| 2026-12-26 | 성공 | security | 1/3 | 0.32220909999999997 | 16 | 36633 | 1 | 2026-12-26-nextjs-december-2026-security-release.md |
| 2026-12-27 | 성공 | algo | 1/3 | 0.19393539999999998 | 10 | 40462 | 4 | 2026-12-27-brute-force.md |
| 2026-12-28 | 실패 | mcp-trend | 1/3 | 0 | 1 | 1916 | 0 | - |
| 2026-12-28 | 실패 | mcp-trend | 1/3 | 0 | 1 | 2026 | 0 | - |
| 2026-12-29 | 성공 | jeongcheogi | 1/3 | 0.1507785 | 8 | 25044 | 1 | 2026-12-29-architecture-patterns.md |
| 2026-12-30 | 성공 | boangisa | 1/3 | 0.1632179 | 8 | 24974 | 0 | 2026-12-30-email-security-pgp-smime.md |
| 2026-12-31 | 성공 | bigdata | 1/3 | 0.13826860000000002 | 6 | 22061 | 0 | 2026-12-31-hdfs-mapreduce.md |
| 2027-01-01 | 성공 | algo | 1/3 | 0.1311523 | 6 | 22196 | 0 | 2027-01-01-array-vs-linked-list.md |
| 2027-01-02 | 성공 | mcp | 1/3 | 0.22464069999999997 | 12 | 38476 | 4 | 2027-01-02-tool-call-retry-idempotency.md |
