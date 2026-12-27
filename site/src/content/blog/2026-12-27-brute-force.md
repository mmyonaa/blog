---
title: "완전 탐색 — 후보를 세고, 빠짐없이 만들고, 필요 없는 갈래를 버리기"
pubDate: 2026-12-27T05:24:38Z
section: "algo"
tags: ["완전탐색", "itertools", "비트마스크", "가지치기", "코딩테스트"]
area: "IMP"
topicId: "brute-force"
related: ["2026-07-23-big-o-notation", "2026-11-24-greedy-intro"]
description: "후보 수로 완전 탐색이 가능한지 판단하고, 조합·순열·부분집합을 파이썬으로 만드는 법과 가지치기가 성립하는 조건을 정리한다."
---

완전 탐색(brute force)은 가능한 답을 빠짐없이 만들어 보고 조건에 맞는 것을 고르는 방법이다. 문제를 받으면 먼저 "후보가 몇 개인가"를 세어 보자. 그 수가 감당할 만하면 더 복잡한 알고리즘은 필요 없다.

## 후보 수부터 센다

| 후보의 모양 | 후보 수 | 예 |
| --- | --- | --- |
| n개 중 k개 고르기 | nCk | 100개 중 3개: 161,700 |
| n개를 줄 세우기 | n! | 10개: 3,628,800 |
| 각각 넣거나 빼기 | 2^n | 20개: 1,048,576 |

여기에 후보 하나를 검사하는 비용을 곱하면 대략의 작업량이 된다. 파이썬이라면 단순 연산 수백만 번은 대체로 무난하고, 수억 번이 되면 시간 제한을 넘기기 쉽다. 정확한 한계는 실행 환경과 연산 내용에 따라 다르다.

## 세 가지 기본 틀

```python
from itertools import combinations, permutations

# 1) 조합: 카드 3장의 합이 limit 이하인 것 중 최댓값
cards, limit = [5, 6, 7, 8, 9], 21
print(max(sum(c) for c in combinations(cards, 3) if sum(c) <= limit))  # 21

# 2) 순열: i번 사람에게 job[i]번 일을 맡길 때의 최소 비용
cost = [[9, 2, 7], [6, 4, 3], [5, 8, 1]]
n = len(cost)
print(min(sum(cost[i][job[i]] for i in range(n))
          for job in permutations(range(n))))  # 9

# 3) 부분집합: 합이 target인 경우의 수 (비트마스크)
nums, target = [3, 34, 4, 12, 5, 2], 9
count = 0
for mask in range(1 << len(nums)):
    total = sum(x for i, x in enumerate(nums) if mask >> i & 1)
    if total == target:
        count += 1
print(count)  # 2
```

비트마스크는 정수의 i번째 비트를 "i번 원소를 골랐는가"로 읽는다. 0부터 `2^n - 1`까지 세면 모든 부분집합이 한 번씩 나온다.

## 가지치기: 볼 필요 없는 후보 버리기

재귀로 후보를 하나씩 만들면, 완성하기 전에 가망 없는 갈래를 끊을 수 있다. 위의 부분집합 문제를 다시 쓰면 다음과 같다.

```python
def count_subsets(nums, target):
    nums = sorted(nums)

    def go(start, remain):
        found = 1 if remain == 0 else 0
        for i in range(start, len(nums)):
            if nums[i] > remain:
                break  # 뒤의 수는 더 작지 않으므로 볼 필요가 없다
            found += go(i + 1, remain - nums[i])
        return found

    return go(0, target)

print(count_subsets([3, 34, 4, 12, 5, 2], 9))  # 2
```

이 코드는 모든 수가 양수일 때만 옳다. 음수가 섞이면 합이 목표를 넘었다가도 다시 줄어들 수 있어 정답을 놓친다. 가지치기를 넣을 때는 "버리는 갈래에 답이 절대 없는가"를 설명할 수 있어야 한다. 또 실제 실행 시간은 줄어들 수 있지만 최악의 경우 복잡도까지 낮아진다고 기대해서는 안 된다.

## 자주 하는 실수

- **중복 세기**: 순서가 상관없는데 순열을 쓰면 같은 선택을 여러 번 센다. 다음 원소는 이전 원소 뒤에서만 고른다.
- **상태 복구 누락**: 재귀에서 공유 리스트나 방문 배열을 바꿨다면 호출에서 돌아온 뒤 되돌려야 한다.

후보가 너무 많다면 그때 구조를 찾는다. 같은 부분 문제가 반복되면 DP를 검토한다. 이때도 완전 탐색 코드는 쓸모가 있다. 작은 무작위 입력에서 두 코드의 결과를 비교하면 빠른 풀이의 오류를 찾을 수 있다.
