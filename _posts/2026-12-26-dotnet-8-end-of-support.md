---
title: ".NET 8 지원 종료 한 달 반, 서버에 남은 8 찾아 옮기기"
date: 2026-12-26 08:00:00 +0900
category: 개발
description: ".NET 8과 9의 지원이 11월 10일에 끝났고 12월 보안 업데이트는 10과 11에만 나왔다. 서버에 남은 .NET 8을 찾는 방법, 런타임만 바꿔 끼울 수 없는 이유, 10으로 올릴 때 동작이 달라지는 곳을 정리했다."
image: /assets/posts/dotnet-8-end-of-support/01-cover.png
tags: [dotnet, dotnet8, dotnet10, CSharp, ASPNETCore, 지원종료, 업그레이드]
---

![.NET 8 지원 종료 한 달 반, 서버에 남은 8 찾아 옮기기](/assets/posts/dotnet-8-end-of-support/01-cover.png)

.NET 8과 .NET 9의 지원이 11월 10일에 끝났다. 8의 마지막 패치는 그날 나온 8.0.34다. 12월 8일 정기 업데이트는 10.0.16과 11.0.1만 나왔고, 공지에 실린 CVE는 26건이다. 이 가운데 8에도 해당하는 것이 있는지는 공지에 없다. 영향받는 버전 칸에 10과 11만 적혀 있을 뿐이다.

지원이 끝나도 앱은 그대로 돌아간다. 그래서 어디에 8이 남았는지부터 찾아야 한다.

## 서버에서 찾기

먼저 서버에서 설치된 런타임을 확인한다.

```powershell
dotnet --list-runtimes
```

![dotnet --list-runtimes 출력 예시에서 8.0 런타임을 표시한 화면](/assets/posts/dotnet-8-end-of-support/02-list-runtimes.png)

이 목록에는 빈틈이 있다. 런타임을 앱 폴더에 넣어 배포하는 자체 포함(self-contained) 앱은 여기에 나오지 않는다. 배포 폴더의 `runtimeconfig.json`까지 뒤져야 한다.

```powershell
Get-ChildItem D:\Apps -Recurse -Filter *.runtimeconfig.json |
  Select-String '"tfm":\s*"net[89]\.0"' |
  Select-Object Path, Line
```

![프레임워크 종속 배포와 자체 포함 배포의 런타임 위치 비교](/assets/posts/dotnet-8-end-of-support/03-deploy-modes.png)

단일 파일로 묶어 게시한 앱은 이 설정도 실행 파일 안에 들어가서 검색에 걸리지 않는다. 그런 앱은 저장소의 `TargetFramework`와 게시 설정을 보는 편이 빠르다. 빌드할 때 나오는 NETSDK1138 경고도 단서가 되지만, `CheckEolTargetFramework`를 꺼 둔 프로젝트에서는 보이지 않는다.

## 런타임만 바꿔 끼울 수는 없다

서버에 10을 깔고 8을 지우면 프레임워크 종속으로 배포한 net8.0 앱은 시작하지 못한다. 기본 롤포워드 정책이 Minor라서 메이저 버전은 넘어가지 않기 때문이다.

![net8.0 앱을 10.0.16만 있는 서버에서 실행했을 때의 롤포워드 결과](/assets/posts/dotnet-8-end-of-support/04-roll-forward.png)

`RollForward`를 Major로 바꾸면 10에서 뜨기는 한다. 소스가 없는 도구를 잠깐 살려 둘 때는 쓸 만하다. 직접 관리하는 앱이라면 `TargetFramework`를 `net10.0`으로 올리고 다시 빌드해 테스트하는 쪽이 맞다.

## 10과 11 중에서는

10은 LTS, 11은 STS인데 지원 종료일은 2028년 11월 14일로 같다. 지원 기간만으로는 10을 고를 이유가 없는 셈이다. 그래도 운영 중인 서비스라면 나는 10으로 간다. 1년 먼저 나와 패치가 16번째까지 쌓였고, 8에서 건너가며 확인할 변경 목록도 하나 적다.

## 올린 뒤 확인할 곳

컴파일 오류는 빌드하면 드러난다. 신경 쓰이는 건 빌드가 통과한 뒤에 동작이 달라지는 항목이다.

![.NET 8과 .NET 10에서 동작이 달라지는 네 가지 항목](/assets/posts/dotnet-8-end-of-support/05-behavior-changes.png)

웹 앱에서는 쿠키 인증을 먼저 본다. 로그인하지 않은 요청이 `[ApiController]` 같은 API 엔드포인트로 들어오면 전에는 로그인 화면으로 넘겼지만, 10부터는 401이나 403을 돌려준다. XHR 요청은 원래도 그랬다. 리디렉션을 전제로 만든 화면이 있다면 그 엔드포인트에만 예전 동작을 붙일 수 있다.

```csharp
app.MapGet("/orders/recent", () => new { Count = 0 })
   .RequireAuthorization()
   .AllowCookieRedirect();
```

BinaryFormatter는 9부터 호출하면 무조건 예외가 난다. 컴파일은 되니 소스에서 이름으로 검색해 두는 게 안전하다. 컨테이너는 `10.0` 기본 태그가 Debian에서 Ubuntu 24.04로 바뀌었다. Dockerfile에서 `apt`로 패키지를 더 설치한다면 이미지를 한 번 빌드해 봐야 한다.

순서를 정한다면 외부에 열린 웹 앱부터 옮기고, 사내 배치와 도구는 그다음에 하겠다. 자체 포함으로 배포한 앱은 10으로 올린 뒤에도 패치가 나올 때마다 다시 게시해야 하니, 이번에 프레임워크 종속으로 바꿀지도 같이 정해 두면 좋다.

## 참고

- [.NET 지원 정책](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core)
- [.NET Blog, 2026년 12월 서비스 업데이트](https://devblogs.microsoft.com/dotnet/dotnet-and-dotnet-framework-december-2026-servicing-updates/)
- [.NET Blog, .NET 8과 .NET 9 지원 종료 안내](https://devblogs.microsoft.com/dotnet/dotnet-8-9-end-of-support/)
- [Microsoft Learn, 사용할 .NET 버전 선택](https://learn.microsoft.com/en-us/dotnet/core/versions/selection)
- [Microsoft Learn, 자체 포함 배포의 런타임 패치](https://learn.microsoft.com/dotnet/core/deploying/runtime-patch-selection)
- [Microsoft Learn, 쿠키 로그인 리디렉션 변경](https://learn.microsoft.com/en-us/dotnet/core/compatibility/aspnet-core/10/cookie-authentication-api-endpoints)
- [Microsoft Learn, BinaryFormatter 제거](https://learn.microsoft.com/dotnet/core/compatibility/serialization/9.0/binaryformatter-removal)
- [Microsoft Learn, 기본 컨테이너 이미지 변경](https://learn.microsoft.com/en-us/dotnet/core/compatibility/containers/10.0/default-images-use-ubuntu)
