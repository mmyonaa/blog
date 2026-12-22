---
title: "해시 테이블은 어떻게 O(1)로 찾나"
pubDate: 2026-12-22T05:24:35Z
section: "algo"
tags: ["해시 테이블", "해시 충돌", "체이닝", "자료구조", "코딩테스트"]
area: "DS"
topicId: "hash-table"
related: ["2026-11-17-two-pointers"]
description: "해시 함수로 저장 위치를 계산하는 원리, 충돌을 푸는 체이닝과 개방 주소법, 적재율과 리사이징까지 직접 구현하며 정리한다."
---

리스트에서 이름 하나를 찾으려면 앞에서부터 차례로 비교해야 한다. 데이터가 100만 개면 최악의 경우 100만 번이다. 해시 테이블은 이 탐색 과정을 계산으로 바꾼다. 키를 보면 어느 칸에 있는지 바로 알 수 있게 저장해 두는 것이다.

## 키를 배열 인덱스로 바꾸기

배열은 인덱스만 알면 원소를 한 번에 꺼낸다. 문제는 키가 `"alice"` 같은 문자열이라 인덱스로 쓸 수 없다는 점이다. 그래서 해시 함수가 키를 정수로 바꾸고, 그 값을 배열 크기로 나눈 나머지를 칸 번호로 쓴다.

```text
index = hash(key) % capacity
```

저장할 때와 찾을 때 같은 계산을 하므로 같은 칸에 도착한다. 여기서 각 칸을 버킷이라고 부른다. 비용은 해시 계산과 배열 접근뿐이라 저장된 데이터 개수와 무관하다.

## 충돌은 피할 수 없다

가능한 키는 사실상 무한한데 버킷 수는 유한하다. 서로 다른 키가 같은 칸에 배정되는 충돌은 반드시 생길 수 있고, 처리 방법은 크게 두 가지다.

- **체이닝**: 버킷마다 목록을 두고, 같은 칸에 온 항목을 이어 붙인다. Java의 `HashMap`이 이 방식을 기반으로 한다.
- **개방 주소법**: 칸이 차 있으면 정해진 규칙에 따라 다른 빈 칸을 찾아간다. CPython의 `dict`가 이 계열이다.

개방 주소법은 삭제에 주의해야 한다. 항목을 지우고 칸을 그냥 비우면, 그 칸을 지나쳐 저장된 항목의 탐색이 거기서 끊긴다. 그래서 보통 "삭제됨" 표시(tombstone)를 남긴다.

어느 방식이든 칸 번호가 같다고 같은 키는 아니므로, 마지막에는 반드시 키 자체를 비교해야 한다.

## 적재율과 리사이징

저장한 항목 수를 버킷 수로 나눈 값을 적재율(load factor)이라 한다. 적재율이 커지면 한 버킷에 항목이 몰려 비교 횟수가 늘어난다. 그래서 일정 기준을 넘으면 버킷 배열을 키우고 모든 항목을 다시 배치한다. 버킷 수가 달라지면 나머지 값도 달라지기 때문에 그대로 복사할 수는 없다.

체이닝으로 직접 구현하면 다음과 같다.

```python
class HashTable:
    def __init__(self, capacity=8):
        self.buckets = [[] for _ in range(capacity)]
        self.size = 0

    def _bucket(self, key):
        return self.buckets[hash(key) % len(self.buckets)]

    def put(self, key, value):
        bucket = self._bucket(key)
        for i, (k, _) in enumerate(bucket):
            if k == key:
                bucket[i] = (key, value)  # 같은 키는 덮어쓴다
                return
        bucket.append((key, value))
        self.size += 1
        if self.size > len(self.buckets) * 0.75:
            self._resize()

    def get(self, key, default=None):
        for k, v in self._bucket(key):
            if k == key:
                return v
        return default

    def _resize(self):
        old = self.buckets
        self.buckets = [[] for _ in range(len(old) * 2)]
        for bucket in old:
            for k, v in bucket:
                self._bucket(k).append((k, v))


table = HashTable()
for i in range(100):
    table.put(f"user{i}", i)

print(table.get("user42"))    # 42
print(table.get("nobody"))    # None
print(len(table.buckets))     # 256
```

리사이징 한 번은 O(n)이다. 하지만 크기를 두 배씩 늘리면 드물게 일어나므로, 삽입 한 번당 분할 상환 비용은 평균적으로 O(1)이다.

## O(1)은 평균이다

해시 테이블의 O(1)은 해시 함수가 키를 버킷에 고르게 흩뿌린다는 전제 위에 있다. 모든 키가 한 버킷에 몰리면 목록을 처음부터 훑는 것과 같아져 O(n)이 된다. 일부 언어와 라이브러리는 해시에 무작위 값을 섞거나, 긴 버킷을 트리로 바꿔 이런 상황을 완화한다.

사용할 때 기억할 점은 두 가지다.

- 키는 저장된 동안 해시 값이 바뀌면 안 된다. 파이썬에서 리스트를 `dict` 키로 쓸 수 없고 튜플은 (원소가 모두 해시 가능하면) 쓸 수 있는 이유다.
- 해시 테이블은 키의 크기 순서를 관리하지 않는다. "10 이상 20 이하"처럼 범위를 묻거나 최솟값을 자주 구한다면 정렬된 배열, 균형 트리, 힙 같은 다른 구조가 낫다.

코딩 테스트에서 "이 값을 본 적이 있는가", "몇 번 나왔는가"를 반복해서 묻는다면 해시 테이블(`set`, `dict`)을 먼저 떠올리면 된다. 메모리를 더 쓰는 대신 매번 훑는 비용을 없애는 선택이다.
