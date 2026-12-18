---
title: "EF Core 11, SQL Server 쓰는 쪽에서 바뀐 것"
date: 2026-12-18 10:00:00 +0900
category: 개발
description: "EF Core 11에서 SQL Server 사용자에게 걸리는 변화. 기본 호환성 수준 160, JSON_CONTAINS 번역, 벡터 열 제외, SqlClient 7.0과 업그레이드 확인 목록."
image: /assets/posts/ef-core-11-sql-server/01-cover.png
tags: [EFCore, EFCore11, SQLServer, dotnet, CSharp, ORM, 개발]
---

![EF Core 11, SQL Server에서 바뀐 것](/assets/posts/ef-core-11-sql-server/01-cover.png)

.NET 11이 나오면서 EF Core 11도 같이 정식 버전이 됐다. 새 기능 문서를 처음부터 끝까지 읽어 보니 양이 꽤 많은데, 절반 가까이는 Cosmos DB 이야기라 SQL Server만 쓰는 입장에서는 건너뛸 부분이 많았다. 여기서는 SQL Server 쪽에서 실제로 코드나 쿼리 결과가 달라지는 것만 추렸다.

## 기본 호환성 수준이 160이 됐다

가장 먼저 볼 것은 이거다. `UseSqlServer`를 그냥 부르면 EF가 가정하는 호환성 수준이 150(SQL Server 2019)에서 160(SQL Server 2022)으로 올라갔다. 그래서 `Math.Min`, `Math.Max` 같은 식이 `LEAST`, `GREATEST`로 번역되고, 일부 `Take`/`Skip` 패턴의 SQL도 바뀐다.

![호환성 수준 설정과 DB 버전별 할 일](/assets/posts/ef-core-11-sql-server/02-compat-level.png)

문서 표에서는 영향도를 Low로 적어 두었지만, 운영 DB가 아직 2019라면 얘기가 다르다. 개발 PC에는 2022가 깔려 있고 운영은 2019인 경우, 로컬 테스트는 다 통과하고 배포 뒤에야 쿼리가 터질 수 있다. DB 버전이 하나라도 낮다면 `UseCompatibilityLevel(150)`을 명시해 두는 편이 마음 편하다. 사실 이전 버전에서도 이 값은 명시해 두는 게 맞았다고 본다.

## Contains가 JSON_CONTAINS로

SQL Server 2025를 쓰고 호환성 수준을 170으로 지정하면, 문자열 목록 같은 기본 타입 컬렉션에 대한 `Contains`가 `OPENJSON` 서브쿼리 대신 `JSON_CONTAINS` 한 줄로 번역된다.

![Contains 번역 비교](/assets/posts/ef-core-11-sql-server/03-json-contains.png)

생성되는 SQL이 짧아진 것도 반갑지만, 읽기 쉬워진 게 더 크다. 실행 계획을 열어 볼 때 서브쿼리를 하나 덜 따라가면 된다. 다만 `JSON_CONTAINS`가 NULL 검색을 지원하지 않아서, 한쪽이 null이 아니라고 확인될 때만 이 번역이 쓰이고 아니면 예전 방식으로 돌아간다. 직접 부르고 싶으면 `EF.Functions.JsonContains()`도 생겼고, 2022부터 되는 `JSON_PATH_EXISTS`도 `EF.Functions.JsonPathExists()`로 쓸 수 있다.

## 벡터 열은 기본으로 안 읽는다

`SqlVector<T>`로 매핑한 열은 이제 엔터티를 읽을 때 `SELECT`에 들어가지 않는다. 임베딩은 열 하나가 수 KB씩 하니, 목록 화면에서 매번 같이 끌고 오던 게 없어진 셈이다. `WHERE`나 `ORDER BY`에서는 여전히 쓸 수 있고, 값이 필요하면 `Select`로 직접 투영하면 된다.

![벡터 열 제외와 발표된 개선 폭](/assets/posts/ef-core-11-sql-server/04-vector-columns.png)

문서에 적힌 수치는 로컬 DB에서 약 9배, 원격 Azure SQL에서 약 22배다. 네트워크를 타는 쪽이 차이가 큰 건 당연해 보인다. 같이 들어온 `VECTOR_SEARCH()`와 벡터 인덱스는 SQL Server 쪽에서 아직 실험 기능이라 API가 바뀔 수 있다고 되어 있으니, 운영 코드에 바로 넣기보다는 지켜볼 생각이다.

그 밖에 전문 검색 카탈로그와 인덱스를 마이그레이션으로 만들 수 있게 됐고, `CONTAINSTABLE`, `FREETEXTTABLE`도 LINQ에서 순위 점수와 함께 쓸 수 있다. `EF.Functions.DateTrunc()`도 추가됐다. to-one 조인 정리로 분할 쿼리 29%, 단일 쿼리 22% 빨라졌다는 수치도 있는데, 이건 따로 손댈 것 없이 받는 개선이다.

## 올리기 전에 확인할 것

![EF Core 10에서 11로 올릴 때 확인 목록](/assets/posts/ef-core-11-sql-server/05-checklist.png)

EF Core 11은 .NET 11에서만 돈다. .NET 10에 머물러 있는 프로젝트라면 여기서 멈춰야 한다. Microsoft.Data.SqlClient도 7.0으로 올라가면서 Entra ID 인증 관련 의존성이 코어 패키지에서 빠졌다. `ActiveDirectoryDefault` 같은 인증을 쓰고 있다면 `Microsoft.Data.SqlClient.Extensions.Azure` 패키지를 따로 추가해야 한다. 코드는 그대로 둬도 된다.

마이그레이션 쪽에는 작지만 좋은 변화가 있다. 모델 스냅샷에 최신 마이그레이션 ID가 기록돼서, 두 브랜치에서 각자 마이그레이션을 만들면 병합할 때 충돌로 드러난다. 예전에는 조용히 합쳐진 뒤에 순서가 꼬인 걸 나중에 알게 되는 일이 있었다.

정리하면 SQL Server 2022 이상에 .NET 11로 옮길 계획이 있다면 굳이 미룰 이유는 없어 보인다. 2019를 같이 쓰는 환경이라면 호환성 수준부터 명시해 두고 올리는 게 순서다.

## 참고

- [What's New in EF Core 11 (Microsoft Learn)](https://learn.microsoft.com/en-us/ef/core/what-is-new/ef-core-11.0/whatsnew)
- [Breaking changes in EF Core 11 (Microsoft Learn)](https://learn.microsoft.com/en-us/ef/core/what-is-new/ef-core-11.0/breaking-changes)
- [dotConnect supports Entity Framework Core 11 (Devart, 2026-11-12)](https://www.devart.com/blog/dotconnect-supports-entity-framework-core-11-json-partial-updates-primitive-collections-full-join-and-more.html)
