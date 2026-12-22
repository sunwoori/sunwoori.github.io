---
title: "ASP.NET·IIS 취약점 NemesIIS, 패치 뒤에 할 일까지"
date: 2026-12-22 10:15:00 +0900
category: 개발
description: "12월 8일과 10일에 나온 ASP.NET·IIS 취약점 두 건(CVE-2026-142748, CVE-2026-105519)은 이미 공격에 쓰이고 있다. 두 업데이트를 모두 설치하고 서버를 재부팅한 뒤, 흔적 확인과 머신 키 교체까지 정리했다."
image: /assets/posts/aspnet-iis-nemesiis/01-cover.png
tags: [ASPNET, IIS, NETFramework, 보안패치, NemesIIS, CVE, 웹서버, 개발]
---

![ASP.NET·IIS 취약점 NemesIIS, 패치 뒤에 할 일까지](/assets/posts/aspnet-iis-nemesiis/01-cover.png)

.NET Framework 위에서 도는 ASP.NET 사이트를 IIS에 올려 두고 있다면 이번 달 패치는 평소처럼 미뤄 둘 일이 아니다. 12월 8일 Patch Tuesday에 나온 ASP.NET 취약점(CVE-2026-142748, 별칭 NemesIIS)과 12월 10일 대역 외로 나온 IIS 취약점(CVE-2026-105519) 두 건이 모두 이미 실제 공격에 쓰이고 있다고 Microsoft가 밝혔다. 정리하다 보니 패치 버튼을 누르는 것보다 그 뒤에 할 일이 더 많았다.

## 하루도 안 걸렸다

NemesIIS는 CVSS 9.8이다. 인증 없이 요청 한 번으로 앱 권한의 코드 실행까지 갈 수 있고, 공개 다음 날 아침부터 공격 시도가 관측됐다. 같은 날 CISA의 악용 취약점 목록에도 올라갔다. 12월 15일에는 감염된 IIS 서버에서 스스로 퍼지는 웜(NemesIIS Autohunt)까지 확인됐다는 내용이 Microsoft 글에 추가됐다.

![12월 8일 패치부터 12월 15일 웜 확인까지의 일정](/assets/posts/aspnet-iis-nemesiis/02-timeline.png)

## 두 건은 서로 다른 패치다

헷갈리기 쉬운 부분이 여기다. NemesIIS는 페이지를 요청 시점에 컴파일하는 ASP.NET 런타임 쪽 문제라서 .NET Framework 3.5와 4.x 보안 업데이트로 고친다. CVE-2026-105519는 IIS가 요청을 처리하면서 한 경로는 인가하고 다른 경로를 실행하게 되는 문제다. 설정에 따라 접근 제한 우회나 정보 노출에서 코드 실행까지 이어지고, 클래식 ASP.NET에서는 머신 키가 새어 나갈 수 있다.

Microsoft는 두 업데이트가 서로를 대체하지 않으니 둘 다 설치하라고 적어 두었다. 12월 8일 Windows 업데이트를 아직 안 깔았다면 12월 10일 대역 외 업데이트가 그것까지 포함한다. Microsoft가 NemesIIS의 영향 범위로 든 건 .NET Framework 3.5와 4.x의 ASP.NET이다.

![두 취약점의 구성 요소, 영향, 패치 날짜 비교 표](/assets/posts/aspnet-iis-nemesiis/03-compare.png)

## 당장 패치를 못 하는 서버라면

운영 서버는 재부팅 시간을 잡기가 쉽지 않다. Microsoft가 안내한 임시 조치는 이렇다. 우선 접근을 꼭 필요한 네트워크와 사용자로 줄인다. 이건 두 취약점 모두에 해당한다. NemesIIS 쪽은 설정으로 더 막을 수 있다. .NET 4.x 앱 풀의 앱에 `Switch.System.IO.UseLegacyPathHandling` 을 `false` 로 준다. 대상 프레임워크가 비어 있거나 4.6.1 이하인 앱은 4.6.2 이상으로 올리는 방법도 있는데, Microsoft는 `<compilation>` 에 적은 `targetFramework` 만으로는 레거시 경로 처리가 꺼지지 않는다고 따로 적어 두었다. 여기에 `<compilation>` 의 `urlLinePragmas` 를 끄고, `.aspx`·`.ascx`·`.master` 의 지시문에 `LinePragmas="true"` 가 있으면 지우라고 한다. 이 설정들은 NemesIIS에만 해당한다.

![web.config에 넣는 임시 설정 예시](/assets/posts/aspnet-iis-nemesiis/04-webconfig.png)

대상 프레임워크를 지정하지 않은 앱은 IIS 기본 사이트를 포함해 그대로 노출된다는 분석도 있다. 오래된 사이트일수록 web.config에 `targetFramework` 가 빠져 있는 경우가 많으니 한 번 열어 볼 만하다. 다만 .NET 2.0~3.5 앱은 이 스위치를 쓸 수 없어서 접근 제한과 WAF 규칙, `urlLinePragmas` 끄기로 버티는 수밖에 없다. 어디까지나 패치 전까지 버티는 용도다.

## 패치 뒤에 할 일

여기서 놓치기 쉬운 게 재부팅이다. IIS를 재시작하거나 앱 풀을 재활용하는 것으로는 적용이 끝나지 않는다. 작업자 프로세스가 파일을 잡고 있어서 서버 전체를 다시 켜야 한다. 그다음 서버마다 업데이트가 실제로 들어갔는지 확인한다.

이미 노출돼 있던 서버라면 흔적도 봐야 한다. `w3wp.exe` 가 `vbc.exe` 를 띄운 뒤 `App_Web_*.dll` 을 불러오고, 같은 프로세스 아래로 cmd나 PowerShell이 붙는 모양이 NemesIIS의 흔적으로 소개됐다. IIS 쪽 취약점은 디스크에 흔적을 남기지 않아서 웹 서버 로그가 가장 중요한 단서다. 쿠키 없는 세션 표식인 `(X(` 나 `%2e%2e` 같은 경로 이동 패턴이 보이는지 찾아보면 된다. Microsoft도 요청 하나나 자식 프로세스 하나만으로 침해라고 단정하지는 말라고 덧붙였다.

침해가 의심되면 머신 키를 바꿔야 한다. 패치는 이미 빼앗긴 키로 들어오는 길까지 막아 주지 않는다. 웹 팜이라면 노드마다 따로 만들지 말고 앱마다 한 쌍을 만들어 모든 노드에 같은 값을 배포한다. 키를 바꾸면 기존 폼 인증 쿠키와 ViewState가 무효가 될 수 있어서, 로그인이 풀리는 정도는 감수해야 한다.

![패치부터 머신 키 교체까지 점검 순서](/assets/posts/aspnet-iis-nemesiis/05-checklist.png)

## 정리

.NET Framework 기반 사이트를 운영 중이라면 두 업데이트 설치, 서버 재부팅, 설치 확인까지가 최소한이고 노출됐던 서버는 로그와 머신 키까지 보는 게 맞다고 생각한다. 오래 손대지 않은 web.config에 대상 프레임워크가 빠져 있지 않은지도 이번에 같이 확인해 두면 좋겠다.

## 참고

- [Microsoft 보안 블로그: Critical ASP.NET and IIS vulnerabilities (2026-12-11, 12-15 갱신)](https://www.microsoft.com/en-us/security/blog/2026/12/11/critical-asp-net-iis-vulnerabilities-exploitation-mitigation-microsoft-defender-guidance/)
- [Dark Reading: Critical Microsoft 'NemesIIS' Flaw Under Active Exploitation](https://darkreading.com/vulnerabilities-threats/critical-microsoft-nemesiis-flaw-active-exploitation)
