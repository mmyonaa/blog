#!/bin/bash
# daily-post.sh — 매일 자동 발행의 바깥 오케스트레이터 (#10)
# 설계: docs/phase3-headless-harness.md (로컬 문서)
#
# 오케스트레이션의 뼈대(루프·성공 판정·재시도·커밋)는 이 스크립트가 소유하고,
# 지능이 필요한 속살(글쓰기 에이전트 루프)만 claude -p에 위임한다.
# 성공 판정은 모델의 응답 문구가 아니라 파일시스템(새 .md 실존)으로 한다.
#
# 사용법:
#   bash scripts/daily-post.sh [section]
#     section 생략 시 로테이션의 다음 차례(아래 SECTIONS 주기, 10칸)
#     mcp-trend는 mcp 섹션의 Mode R(생태계 동향 리서치) — 발행되는 글의 section은 mcp다.
#   SKIP_PUSH=1 bash scripts/daily-post.sh   # 커밋까지만, push 생략(로컬 테스트)
#   PRINT_SECTION=1 bash scripts/daily-post.sh   # 고른 섹션만 출력하고 종료(발행 없음)
set -euo pipefail
cd "$(dirname "$0")/.."

CONTENT_DIR="${CONTENT_DIR:-site/src/content/blog}"
RESULT_JSON="${TMPDIR:-/tmp}/daily-post-result.json"
MAX_ATTEMPTS=3

# 섹션 로테이션 — 10칸 주기를 돌며, 최근 글이 주기의 어디까지 왔는지 보고 다음 칸을 고른다.
# 날짜로 계산하면 실행이 다음 날짜로 밀릴 때 그날 차례가 통째로 사라진다. 최근 글 기준이면
# 실행이 늦거나 하루를 건너뛰어도 순서가 그대로 이어진다. 글이 생기기 전까지는 같은 섹션이
# 나오므로 재실행해도 안전하다(글이 생긴 날의 재실행은 워크플로의 guard가 막는다).
# mcp-trend는 별도 섹션이 아니라 "mcp 섹션 + Mode R" 실행 모드다(아래 분기 참조).
#
# 비중: algo·bigdata·boangisa는 한 주기에 두 칸씩(6/10), 나머지 넷은 한 칸씩이다.
# 같은 섹션이 두 칸이라 직전 글 하나로는 주기 위치가 갈리지 않으므로 직전 두 편의 순서로
# 위치를 찾는다. 그래서 주기 안의 연속 두 칸 조합(끝→처음 포함)은 모두 달라야 한다 — 아래
# check_rotation이 어긋나면 실행을 멈춘다. 순서를 바꿀 땐 이 조건만 지키면 된다.
SECTIONS=(algo mcp bigdata boangisa security algo mcp-trend jeongcheogi boangisa bigdata)

check_rotation() {
  local n=${#SECTIONS[@]} i pairs
  pairs=$(for i in "${!SECTIONS[@]}"; do
    echo "${SECTIONS[$i]}>${SECTIONS[$(( (i + 1) % n ))]}"
  done | sort | uniq -d)
  if [ -n "$pairs" ]; then
    echo "::error::로테이션 주기에 같은 연속 두 칸이 반복된다: $pairs" >&2
    exit 1
  fi
}
check_rotation

in_rotation() {
  local s
  for s in "${SECTIONS[@]}"; do [ "$s" = "$1" ] && return 0; done
  return 1
}

# 글 하나의 차례 이름. mcp 섹션 중 리서치 종합 글은 mcp-trend 차례다.
slot_of() {
  local sec
  sec=$(sed -n 's/^section: *"\{0,1\}\([a-z-]*\).*/\1/p' "$1" | head -1)
  if [ "$sec" = "mcp" ] && grep -q '^generated: *"\{0,1\}research-synthesis' "$1"; then
    echo "mcp-trend"
  else
    echo "$sec"
  fi
}

# 최근 글부터 거슬러 올라가 주기에 있는 차례 두 개(last = 가장 최근, prev = 그 앞)를 모은다.
# 정렬: 파일명 날짜(그 글이 채운 날) → 같은 날이면 pubDate. 주기에 없는 섹션(web 등)은 건너뛴다.
next_section() {
  local f slot i n=${#SECTIONS[@]} last="" prev=""
  while read -r f; do
    slot=$(slot_of "$f")
    in_rotation "$slot" || continue
    if [ -z "$last" ]; then last=$slot; else prev=$slot; break; fi
  done < <(
    for f in "$CONTENT_DIR"/*.md; do
      [ -e "$f" ] || continue
      printf '%s %s %s\n' "$(basename "$f" | cut -c1-10)" \
        "$(sed -n 's/^pubDate: *//p' "$f" | head -1)" "$f"
    done | sort -r | cut -d' ' -f3-
  )
  if [ -z "$last" ]; then echo "${SECTIONS[0]}"; return; fi  # 주기에 있는 글이 없으면 첫 칸

  # 1) prev→last가 주기의 연속 두 칸과 맞는 자리(조합이 유일하므로 많아야 한 곳)
  for i in "${!SECTIONS[@]}"; do
    if [ "${SECTIONS[$i]}" = "$last" ] && [ "${SECTIONS[$(( (i - 1 + n) % n ))]}" = "$prev" ]; then
      echo "${SECTIONS[$(( (i + 1) % n ))]}"
      return
    fi
  done
  # 2) 맞는 자리가 없으면(주기 변경 직후·수동 발행 등) last가 처음 나오는 자리의 다음 칸
  for i in "${!SECTIONS[@]}"; do
    if [ "${SECTIONS[$i]}" = "$last" ]; then
      echo "${SECTIONS[$(( (i + 1) % n ))]}"
      return
    fi
  done
}

SECTION="${1:-$(next_section)}"
if [ -n "${PRINT_SECTION:-}" ]; then echo "$SECTION"; exit 0; fi

# 등록된 것은 빌드 산출물(dist/) — 없으면 빌드부터.
[ -f server/dist/index.js ] || pnpm --filter @blog-mcp/server build

new_post=""
auth_failed=0
for attempt in $(seq 1 "$MAX_ATTEMPTS"); do
  echo "[$attempt/$MAX_ATTEMPTS] section=$SECTION 발행 시도"
  before=$(git status --porcelain "$CONTENT_DIR" | awk '/^\?\?/{print $2}' | sort)

  # 프롬프트는 서버의 빌더가 단일 출처 — print-prompt CLI로 뽑아 주입.
  # (MCP 슬래시 프롬프트는 헤드리스에서 "Unknown command"로 발동 불가 — 2026-08-10 판가름)
  # security·mcp-trend 차례는 Mode R(#17 리서치 종합) — 시사성 소재라 웹 근거로 쓴다.
  # mcp-trend는 mcp 섹션의 리서치 실행(#71) — 프롬프트에는 실제 section(mcp)을 넘긴다.
  # TAVILY_API_KEY 미설정이면 도구가 안내 에러를 돌려주므로 파이프라인은 안 깨진다.
  if [ "$SECTION" = "security" ] || [ "$SECTION" = "mcp-trend" ]; then
    RESEARCH_SECTION="$SECTION"
    [ "$SECTION" = "mcp-trend" ] && RESEARCH_SECTION="mcp"
    PROMPT=$(node server/dist/print-prompt.js --research "$RESEARCH_SECTION")
    TOOLS="mcp__blog-mcp__search_web,mcp__blog-mcp__read_url,mcp__blog-mcp__publish_post"
  else
    PROMPT=$(node server/dist/print-prompt.js "$SECTION")
    TOOLS="mcp__blog-mcp__suggest_topic,mcp__blog-mcp__publish_post"
  fi
  claude -p "$PROMPT" \
    --mcp-config .mcp.json \
    --allowedTools "$TOOLS,ReadMcpResourceTool,ListMcpResourcesTool" \
    --max-turns 30 \
    --output-format json >"$RESULT_JSON" || true

  after=$(git status --porcelain "$CONTENT_DIR" | awk '/^\?\?/{print $2}' | sort)
  new_post=$(comm -13 <(echo "$before") <(echo "$after") | head -1)
  [ -n "$new_post" ] && break

  # 실패 사유를 로그에 남긴다 — claude -p의 출력은 RESULT_JSON으로만 가서
  # 콘솔엔 "파일이 안 생겼다"만 남았고, 원인 판별에 매번 아티팩트 다운로드가 필요했다
  # (2026-09-17: OAuth 토큰 revoke → 401인데 로그만 봐선 알 수 없었다).
  api_status=""
  if command -v jq >/dev/null 2>&1 && [ -s "$RESULT_JSON" ]; then
    echo "실패 — 새 글 파일이 생기지 않음: $(jq -r '.result // "result 필드 없음"' "$RESULT_JSON")"
    api_status=$(jq -r '.api_error_status // empty' "$RESULT_JSON" 2>/dev/null || echo "")
  else
    echo "실패 — 새 글 파일이 생기지 않음 (결과 JSON 없음)"
  fi

  # 인증 실패는 재시도해도 같은 결과다 — 남은 시도를 태우지 말고 즉시 중단.
  if [ "$api_status" = "401" ]; then
    auth_failed=1
    break
  fi
done

# 학습 기록(#43) — 실행 관측치를 한 줄 누적. 몇 주치가 프롬프트·훅 규칙 개선의 근거가 된다.
LEARN_FILE="docs/orchestrator-learnings.md"
cost="?"; turns="?"; dur="?"; denials="?"
if command -v jq >/dev/null 2>&1 && [ -s "$RESULT_JSON" ]; then
  read -r cost turns dur denials < <(
    jq -r '[(.total_cost_usd // "?"), (.num_turns // "?"), (.duration_ms // "?"), ((.permission_denials // []) | length)] | @tsv' \
      "$RESULT_JSON" 2>/dev/null || echo "? ? ? ?"
  )
fi
record_learning() { # $1=결과 $2=파일명
  [ -f "$LEARN_FILE" ] || return 0 # 기록 파일이 없으면(로컬 특수 상황) 조용히 생략
  printf '| %s | %s | %s | %s/%s | %s | %s | %s | %s | %s |\n' \
    "$(date +%Y-%m-%d)" "$1" "$SECTION" "$attempt" "$MAX_ATTEMPTS" \
    "$cost" "$turns" "$dur" "$denials" "$2" >>"$LEARN_FILE"
}

if [ -z "$new_post" ]; then
  record_learning "실패" "-"
  git add "$LEARN_FILE" 2>/dev/null && git commit -m "chore(learnings): 자동 발행 실패 기록 $(date +%Y-%m-%d)" >/dev/null 2>&1 || true
  [ "${SKIP_PUSH:-0}" = "1" ] || git push || true
  if [ "$auth_failed" = "1" ]; then
    echo "::error::인증 실패(401) — CLAUDE_CODE_OAUTH_TOKEN이 만료/폐기됐다. claude setup-token으로 재발급 후 시크릿 갱신 필요."
  else
    echo "::error::발행 실패 — ${MAX_ATTEMPTS}회 시도 모두 새 글이 생기지 않음"
  fi
  exit 1
fi

record_learning "성공" "$(basename "$new_post")"
echo "관측: 비용 \$${cost} · ${turns}턴 · ${dur}ms · 도구거부 ${denials}건"

# 커밋 — 프론트매터에서 섹션·제목을 뽑아 기존 관례(post(section): 제목)를 따른다.
title=$(sed -n 's/^title: *"\{0,1\}\(.*\)"\{0,1\}$/\1/p' "$new_post" | head -1 | sed 's/"$//')
sec=$(sed -n 's/^section: *"\{0,1\}\([a-z]*\).*/\1/p' "$new_post" | head -1)
git add "$new_post"
[ -f "$LEARN_FILE" ] && git add "$LEARN_FILE"
git commit -m "post(${sec:-$SECTION}): ${title:-자동 발행} — 자동 발행 $(date +%Y-%m-%d)"
[ "${SKIP_PUSH:-0}" = "1" ] || git push
echo "발행 완료: $new_post"
