---
title: "SQL Server 2025 정규식 함수 7개 정리"
date: 2026-12-12 12:50:00 +0900
category: 개발
description: "REGEXP_LIKE부터 REGEXP_SPLIT_TO_TABLE까지, 호환성 수준과 입력 크기 제한까지 같이 봤다."
image: /assets/posts/sqlserver-2025-regex/01-cover.png
tags: [SQLServer2025, TSQL, 정규식, REGEXP, 데이터베이스, SQL]
---

![T-SQL에 정규식 함수가 들어왔다](/assets/posts/sqlserver-2025-regex/01-cover.png)

T-SQL로 문자열을 다루다 보면 LIKE와 PATINDEX로 버티다가 결국 CLR 함수를 만들거나 애플리케이션 쪽으로 넘기게 된다. SQL Server 2025에서 정규식 함수가 정식으로 들어왔고, 2025년 11월 18일 Microsoft가 정식 지원을 발표했다. 올해 5월에는 CU5에서 varchar(max), nvarchar(max)까지 받도록 범위가 넓어졌다. 써 보기 전에 정리해 둔 내용을 남긴다.

## 함수는 일곱 개

![정규식 함수 7개와 돌려주는 값](/assets/posts/sqlserver-2025-regex/02-functions.png)

스칼라 함수가 다섯 개, 테이블 반환 함수가 두 개다. 제일 자주 쓸 것은 REGEXP_LIKE와 REGEXP_REPLACE일 것 같다. REGEXP_LIKE는 참/거짓을 돌려주니까 WHERE 절에 바로 넣으면 된다.

```sql
SELECT CustomerId, Phone
FROM dbo.Customers
WHERE NOT REGEXP_LIKE(Phone, '^010-[0-9]{4}-[0-9]{4}$');
```

형식이 틀어진 전화번호를 찾는 쿼리다. LIKE로도 비슷하게 흉내는 낼 수 있지만 반복 횟수를 쓸 수 없어서 `[0-9]`를 여러 번 늘어놓아야 했다.

REGEXP_SPLIT_TO_TABLE은 구분자가 여러 종류 섞인 문자열을 자를 때 편하다. STRING_SPLIT은 구분자를 한 글자만 받는데, 이쪽은 패턴을 받는다.

```sql
SELECT *
FROM REGEXP_SPLIT_TO_TABLE('서울, 부산;대구 ;광주', '\s*[,;]\s*');
```

## 숫자만 남기기

![중첩 REPLACE와 REGEXP_REPLACE 비교](/assets/posts/sqlserver-2025-regex/03-replace.png)

개인적으로 가장 반가운 건 이 부분이다. 사람이 직접 입력한 전화번호나 사업자번호에는 하이픈, 공백, 점, 괄호가 제멋대로 섞여 있다. 지금까지는 REPLACE를 겹겹이 감싸거나 TRANSLATE로 정리했는데, 새 기호가 보일 때마다 한 겹씩 늘어났다. 이제는 숫자가 아닌 것을 전부 지우라고 한 줄로 쓰면 끝난다.

## 호환성 수준을 먼저 본다

![호환성 수준별로 쓸 수 있는 함수](/assets/posts/sqlserver-2025-regex/04-compat.png)

서버를 2025로 올렸다고 다 되는 건 아니다. REGEXP_LIKE, REGEXP_MATCHES, REGEXP_SPLIT_TO_TABLE은 데이터베이스 호환성 수준이 170 이상이어야 한다. 나머지 넷은 수준과 관계없이 쓸 수 있다. 업그레이드한 뒤에도 호환성 수준을 예전 값으로 두는 경우가 많으니, sys.databases에서 compatibility_level부터 확인하는 게 순서다. 올리는 건 ALTER DATABASE 한 줄이지만 실행 계획이 바뀔 수 있어서 운영 DB라면 테스트를 먼저 거치는 편이 낫다.

## 크기 제한과 플래그

![입력 크기 제한과 플래그](/assets/posts/sqlserver-2025-regex/05-limits.png)

CU5 이후 max 타입을 받긴 하지만 함수 한 번에 넣을 수 있는 입력은 2MB까지다. 글자 수가 아니라 UTF-8 바이트로 센다. 한글은 한 글자가 3바이트라서 생각보다 빨리 찬다. 넘으면 조용히 잘라내지 않고 19311 오류를 낸다는 점은 마음에 든다. 패턴 문자열은 8,000바이트까지다.

플래그는 `'i'`(대소문자 무시), `'m'`(여러 줄), `'s'`(점이 줄바꿈까지 포함), `'c'`(대소문자 구분, 기본값)가 있다.

## 정리하며

정규식이 들어왔다고 모든 검색을 정규식으로 바꿀 생각은 없다. 인덱스를 타야 하는 조회는 여전히 `LIKE '접두어%'`가 낫고, 큰 테이블 전체에 정규식을 돌리면 느릴 수밖에 없다. 대신 데이터 정리, 입력값 검사, 한 번씩 돌리는 점검 쿼리에는 바로 쓸 생각이다. CLR 어셈블리로 정규식을 붙여 쓰던 곳이 있다면 하나씩 걷어낼 이유가 생겼다.

---

참고

- [General Availability Announcement: Regex Support in SQL Server 2025 & Azure SQL](https://devblogs.microsoft.com/azure-sql/general-availability-announcement-regex-support-in-sql-server-2025-azure-sql/) (Microsoft Azure SQL 개발 블로그, 2025.11.18)
- [Regex support for LOB types in T-SQL](https://devblogs.microsoft.com/azure-sql/regex-support-for-lob-types-in-t-sql-available-in-azure-sql-sql-server-2025/) (Microsoft Azure SQL 개발 블로그, 2026.5.22)
{: .refs}
