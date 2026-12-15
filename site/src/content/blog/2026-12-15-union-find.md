---
title: "유니온 파인드 — 두 원소가 같은 집합인지 거의 O(1)에 답하기"
pubDate: 2026-12-15T00:48:26Z
section: "algo"
tags: ["유니온파인드", "서로소 집합", "크루스칼", "그래프", "코딩테스트"]
area: "GRP"
topicId: "union-find"
follows: "2026-08-02-bfs-dfs"
related: ["2026-11-10-dijkstra"]
description: "서로소 집합을 트리로 표현해 합치기(union)와 대표 찾기(find)를 처리하는 유니온 파인드의 원리, 경로 압축과 크기 기준 합치기, 사이클 검출과 크루스칼 MST 응용."
---

"A와 B가 같은 그룹인가?"라는 질문이 연결이 계속 추가되는 상황에서 반복해서 들어온다고 하자. 매번 BFS·DFS로 그래프를 훑으면 질의마다 O(V+E)가 든다. 유니온 파인드(Union-Find, 서로소 집합 자료구조)는 이 질문을 사실상 상수 시간에 답한다. 대신 할 수 있는 일은 두 가지뿐이다. 두 집합을 **합치기(union)**, 원소가 속한 집합의 **대표 찾기(find)**. 집합을 다시 쪼개는 연산은 없다.

## 집합을 트리로 표현한다

각 원소는 `parent` 배열에 부모를 하나 가리킨다. 자기 자신을 가리키는 원소가 그 트리의 루트, 곧 집합의 대표다.

- `find(x)`: 부모를 따라 루트까지 올라가 루트를 돌려준다.
- `union(a, b)`: 두 원소의 루트를 찾고, 한쪽 루트를 다른 쪽 루트 밑에 붙인다.
- 두 원소가 같은 집합인지는 `find(a) == find(b)`로 판정한다.

이대로만 구현하면 트리가 한 줄로 길게 늘어질 수 있다. 0→1→2→…처럼 붙으면 find가 O(n)이 된다. 그래서 두 가지 최적화를 함께 쓴다.

## 두 가지 최적화

**경로 압축(path compression)**: find로 루트를 찾은 뒤, 지나온 원소들이 모두 루트를 직접 가리키게 고친다. 다음 find는 한 번에 끝난다.

**크기 기준 합치기(union by size)**: 합칠 때 원소 수가 적은 트리를 큰 트리의 루트 밑에 붙인다. 트리 높이가 O(log n)을 넘지 않는다. 높이를 기준으로 하는 union by rank도 같은 효과를 낸다.

둘을 함께 쓰면 연산당 비용이 역아커만 함수 α(n)이 된다. α(n)은 현실적인 입력 크기에서 4를 넘지 않아 사실상 상수로 본다.

```python
class UnionFind:
    def __init__(self, n):
        self.parent = list(range(n))
        self.size = [1] * n

    def find(self, x):
        root = x
        while self.parent[root] != root:
            root = self.parent[root]
        while self.parent[x] != root:          # 경로 압축
            self.parent[x], x = root, self.parent[x]
        return root

    def union(self, a, b):
        ra, rb = self.find(a), self.find(b)
        if ra == rb:
            return False                       # 이미 같은 집합
        if self.size[ra] < self.size[rb]:      # 작은 트리를 큰 트리 밑에
            ra, rb = rb, ra
        self.parent[rb] = ra
        self.size[ra] += self.size[rb]
        return True


uf = UnionFind(6)
uf.union(0, 1)
uf.union(1, 2)
uf.union(3, 4)
print(uf.find(2) == uf.find(0))   # True
print(uf.find(4) == uf.find(0))   # False
print(uf.size[uf.find(0)])        # 3
```

find를 재귀로 쓰면 코드가 짧아지지만, 파이썬은 기본 재귀 한도(대략 1000) 때문에 긴 체인에서 `RecursionError`가 날 수 있다. 위처럼 반복문으로 쓰면 그 걱정이 없다. `union`이 합쳤는지 여부를 `bool`로 돌려주게 해 두면 아래 응용이 간단해진다.

## 응용 1 — 무방향 그래프의 사이클 검출

간선 (a, b)를 하나씩 union한다. 이미 같은 집합인 두 정점을 잇는 간선이 나오면, 그 둘 사이에 다른 경로가 이미 있다는 뜻이므로 사이클이다.

```python
edges = [(0, 1), (1, 2), (2, 0), (3, 4)]
g = UnionFind(5)
for a, b in edges:
    if not g.union(a, b):
        print("cycle:", (a, b))   # cycle: (2, 0)
```

## 응용 2 — 크루스칼 최소 신장 트리

크루스칼(Kruskal) 알고리즘은 간선을 가중치 오름차순으로 보며, 사이클을 만들지 않는 간선만 고른다. "사이클을 만드는가"의 판정이 바로 union의 반환값이다.

```python
def kruskal(n, edges):
    uf = UnionFind(n)
    total, picked = 0, []
    for w, a, b in sorted(edges):
        if uf.union(a, b):
            total += w
            picked.append((a, b, w))
    return total, picked

edges = [(4, 0, 1), (1, 0, 2), (3, 1, 2), (2, 1, 3), (5, 2, 3)]
print(kruskal(4, edges))  # (6, [(0, 2, 1), (1, 3, 2), (1, 2, 3)])
```

정렬이 O(E log E)로 지배적이고, union·find는 거의 공짜다. 신장 트리는 간선이 n-1개가 되면 완성되므로, 그 시점에 반복을 끊어도 된다.

## 언제 쓰고 언제 안 쓰나

| 상황 | 적합 여부 |
|---|---|
| 연결이 계속 추가되며 "같은 그룹인가"를 반복 질의 | O |
| 연결 요소 개수·크기 세기 | O (`size` 배열 활용) |
| 간선 삭제가 섞인 동적 연결성 | X (분리 연산이 없다) |
| 두 정점 사이의 실제 경로·거리 | X (BFS·다익스트라의 몫) |

코딩테스트에서는 "친구 네트워크 크기", "섬 연결하기", "네트워크 개수" 같은 문제가 전형이다. 문제에 "그룹", "연결되어 있는가", "합친다"는 말이 반복되면 유니온 파인드를 먼저 떠올리면 된다.
