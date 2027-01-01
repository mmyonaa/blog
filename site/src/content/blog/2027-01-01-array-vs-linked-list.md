---
title: "배열 vs 연결 리스트 — 삽입이 O(1)이라는 말의 조건"
pubDate: 2027-01-01T05:24:34Z
section: "algo"
tags: ["배열", "연결 리스트", "deque", "자료구조", "코딩테스트"]
area: "DS"
topicId: "array-vs-linked-list"
related: ["2026-12-22-hash-table"]
description: "배열과 연결 리스트의 메모리 배치에서 연산별 시간 복잡도가 어떻게 갈리는지 보고, 파이썬 list와 deque 중 무엇을 고를지 정리한다."
---

"배열은 조회가 빠르고 연결 리스트는 삽입·삭제가 빠르다"는 설명은 절반만 맞다. 어디에 삽입하는지, 그 위치를 이미 알고 있는지에 따라 결과가 달라진다. 두 구조가 값을 메모리에 놓는 방식부터 보면 이유가 분명해진다.

## 붙여 놓기와 이어 놓기

배열은 같은 크기의 칸을 연속된 메모리에 붙여 놓는다. `i`번째 칸의 주소는 계산 한 번으로 나온다.

```text
주소(i) = 시작 주소 + i * 칸 크기
```

연결 리스트는 값과 다음 노드의 참조를 묶은 노드를 이어 놓는다. 노드가 메모리 어디에 있어도 되지만, `i`번째 값을 읽으려면 처음부터 `i`번 따라가야 한다.

## 연산별 비용

아래 표는 head만 가진 단일 연결 리스트를 기준으로 한다.

| 연산 | 배열 | 연결 리스트 |
| --- | --- | --- |
| i번째 조회 | O(1) | O(n) |
| 맨 앞 삽입·삭제 | O(n) | O(1) |
| 맨 뒤 삽입 | 동적 배열은 분할 상환 O(1) | O(n), tail이 있으면 O(1) |
| 알고 있는 노드(칸) 뒤에 삽입 | O(n) | O(1) |

배열은 중간에 값을 넣으려면 뒤의 원소를 한 칸씩 밀어야 한다. 연결 리스트는 참조만 바꾸면 된다.

```python
class Node:
    def __init__(self, value, next=None):
        self.value = value
        self.next = next

def to_list(head):
    result = []
    while head:
        result.append(head.value)
        head = head.next
    return result

head = Node(1, Node(2, Node(4)))

# 값이 2인 노드를 찾는다: O(n)
node = head
while node.value != 2:
    node = node.next

# 찾은 노드 뒤에 삽입한다: O(1)
node.next = Node(3, node.next)
print(to_list(head))  # [1, 2, 3, 4]

# 방금 넣은 노드를 삭제한다: O(1)
node.next = node.next.next
print(to_list(head))  # [1, 2, 4]
```

여기서 O(1)인 것은 참조를 바꾸는 부분뿐이다. 위치를 값이나 순번으로 찾아야 한다면 전체 작업은 O(n)이다. 또 단일 연결 리스트에서 어떤 노드 자체를 지우려면 앞 노드를 알아야 한다. tail 참조가 있어도 맨 뒤 삭제가 O(n)인 이유다. 앞 참조까지 갖는 이중 연결 리스트는 이 문제를 해결하는 대신 메모리를 더 쓴다.

## 표에 안 보이는 차이

같은 O(n) 순회라도 C 배열처럼 값이 연속해 있으면 대체로 더 빠르다. CPU는 메모리를 캐시 라인 단위로 읽어 오므로 이웃한 값이 함께 올라오기 때문이다. 연결 리스트는 노드가 흩어질 수 있고, 참조를 저장할 공간도 따로 든다.

## 파이썬에서는 무엇을 쓸까

파이썬의 `list`는 연결 리스트가 아니라 동적 배열이다(객체 참조를 연속으로 저장한다). 공간이 모자라면 더 큰 공간을 확보해 옮기는데, 여유분을 미리 잡아 두므로 `append`는 분할 상환 O(1)이다. 반면 `pop(0)`과 `insert(0, x)`는 O(n)이다.

양 끝에서 넣고 빼야 한다면 `collections.deque`를 쓴다.

```python
from collections import deque

queue = deque([1, 2, 3])
queue.append(4)        # 뒤에 삽입: O(1)
queue.appendleft(0)    # 앞에 삽입: O(1)
print(queue.popleft()) # 0
print(queue.pop())     # 4
print(list(queue))     # [1, 2, 3]
```

CPython의 `deque`는 여러 칸짜리 블록을 이중으로 연결한 구조다. 양 끝 연산은 빠르지만 가운데 인덱스 접근은 O(n)이다.

## 고르는 기준

- 인덱스 접근이나 이분 탐색이 필요하면 배열(`list`)
- 큐처럼 앞에서 꺼내는 일이 잦으면 `deque`
- 노드 참조를 들고 중간 삽입·삭제를 반복하면 연결 리스트 (LRU 캐시의 해시 테이블 + 이중 연결 리스트 조합이 대표적이다)

코딩테스트에서는 "연산이 일어나는 위치가 어디인가"와 "그 위치를 어떻게 알아내는가"를 먼저 따져 보면 선택이 쉬워진다.
