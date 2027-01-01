---
title: "윈도우 서버 2016과 .NET 4.6.2, 1월 12일에 끝난다"
date: 2027-01-01 08:00:00 +0900
category: 개발
description: "1월 12일 윈도우 서버 2016과 .NET Framework 4.6.2의 지원이 같은 날 끝난다. 4.8로 올리면 해결되는지, 내 서버 버전은 어떻게 확인하는지, 결제 뒤 로그인이 풀리는 문제까지 표와 그림으로 정리했다."
image: /assets/posts/windows-server-2016-net-462-eol/01-cover.png
tags: [개발, dotNET, WindowsServer2016, ASPNET, IIS, 지원종료, PowerShell]
---

![윈도우 서버 2016과 .NET 4.6.2, 1월 12일에 끝난다](/assets/posts/windows-server-2016-net-462-eol/01-cover.png)

몇 년째 문제없이 돌아서 아무도 손대지 않는 서버가 어느 회사에나 한두 대는 있다. 그게 윈도우 서버 2016이라면 이번에는 봐야 한다. 지원이 1월 12일에 끝난다. 거기에 처음부터 깔려 있던 .NET Framework 4.6.2도 같은 날이다.

지원이 끝나도 서버는 꺼지지 않는다. 13일 아침에도 사이트는 멀쩡히 열린다. 대신 그 뒤에 발견되는 보안 구멍은 돈을 내고 연장하지 않는 한 막아 주지 않는다. 오래된 ASP.NET 사이트나 사내 프로그램을 맡고 있다면 남은 열하루 동안 뭘 확인하면 되는지 정리했다. 명령은 공식 문서를 보고 적은 것이고, 내 서버에서 돌린 결과를 옮긴 글은 아니다.

| 궁금한 것 | 짧은 답 |
|---|---|
| 언제 끝나나 | 2027년 1월 12일(미국 시간) |
| 13일에 사이트가 멈추나 | 아니다. 보안 업데이트가 끊긴다 |
| .NET만 4.8로 올리면 되나 | 서버가 2016이면 안 된다 |
| 프로그램을 다시 빌드해야 하나 | 대개 필요 없다 |
| 시간이 모자라면 | 유료 연장이 최대 3년 있다 |

## 헷갈리기 쉬운 말부터

| 말 | 쉬운 뜻 |
|---|---|
| .NET Framework | 윈도우에서 C# 프로그램을 돌려 주는 바탕. 요즘 나오는 .NET 10과는 다른 제품이다 |
| 런타임 | 서버에 실제로 설치된 .NET. 프로그램은 이 위에서 돈다 |
| 대상 버전 | 프로그램을 만들 때 "이 버전에 맞춘다"고 적어 둔 값 |
| IIS | 윈도우 서버에 들어 있는 웹 서버. ASP.NET 사이트가 여기서 열린다 |
| ESU | 지원이 끝난 뒤에 돈을 내고 받는 보안 업데이트 |

이 글에서 제일 중요한 구분은 런타임과 대상 버전이다. 둘 다 4.6.2라고 적혀 있어도 뜻이 전혀 다르다.

## 지원은 맨 아래층을 따라간다

건물로 치면 이렇다. 1층이 윈도우 서버, 2층이 .NET 런타임, 3층이 내가 만든 프로그램이다. 2층을 새로 고쳐도 1층이 철거 대상이면 소용이 없다.

![윈도우 서버, 런타임, 프로그램의 세 층](/assets/posts/windows-server-2016-net-462-eol/02-layers.png)

마이크로소프트는 4.5.2 이후의 .NET Framework를 윈도우의 부품으로 본다. 부품은 얹혀 있는 윈도우와 지원 기간이 같다. 여기서 두 가지가 갈린다.

**서버가 2016인 경우.** 런타임을 4.8로 올려도 1월 12일 이후에는 지원이 끝난 윈도우 위에 있는 셈이다. 4.8에는 따로 적힌 종료일이 없어서 "올렸으니 됐다"고 넘기기 쉬운데, 윈도우 날짜를 봐야 한다.

**서버가 2019 이상인 경우.** `web.config`에 4.6.2라고 적혀 있어도 급하지 않다. .NET Framework 4.x는 한 서버에 하나만 깔린다. 새 버전을 설치하면 옛것을 덮어쓰고, 4.6.2에 맞춰 만든 프로그램도 그 위에서 돈다. 2019에는 처음부터 4.7.2가 들어 있다.

그러니까 급한 건 '4.6.2라고 적힌 프로그램'이 아니라 '2016에서 돌고 있는 서버'다.

| 윈도우 서버 | 처음 든 버전 | 올릴 수 있는 끝 |
|---|---|---|
| 2016 | 4.6.2 | 4.8 |
| 2019 | 4.7.2 | 4.8 |
| 2022 | 4.8 | 4.8.1 |
| 2025 | 4.8.1 | 4.8.1 |

오른쪽 칸은 설치할 수 있는 가장 높은 버전이다. 2016에 4.8.1을 깔려고 하면 안 된다.

## 1단계. 서버가 몇 버전인지 본다

서버에서 PowerShell을 열고 이 두 줄을 넣는다. 읽기만 하는 명령이라 바뀌는 건 없다.

```powershell
(Get-CimInstance Win32_OperatingSystem).Caption
Get-ItemPropertyValue 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' -Name Release
```

첫 줄은 윈도우 이름을 보여 준다. `2016`이 들어 있으면 이 글의 대상이다.

둘째 줄은 .NET Framework 버전을 숫자로 알려 준다. 4.6.2 같은 이름이 아니라 394802처럼 나와서 처음 보면 당황스럽다. 아래 표와 맞춰 보면 된다.

| Release 값 | 버전 |
|---|---|
| 394802 이상 | 4.6.2 |
| 460798 이상 | 4.7 |
| 461308 이상 | 4.7.1 |
| 461808 이상 | 4.7.2 |
| 528040 이상 | 4.8 |
| 533320 이상 | 4.8.1 |

같은 버전이라도 윈도우에 따라 값이 조금씩 다르다. 그래서 '같은지'가 아니라 '이상인지'로 본다. 윈도우 서버 2016에 4.8을 깔면 528049가 나오는데, 528040보다 크고 533320보다 작으니 4.8이다.

서버가 여러 대면 이름을 한 줄에 하나씩 적은 `servers.txt`를 만들고 한꺼번에 물어본다.

```powershell
Invoke-Command -ComputerName (Get-Content .\servers.txt) {
  [pscustomobject]@{
    OS      = (Get-CimInstance Win32_OperatingSystem).Caption
    Release = Get-ItemPropertyValue 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' -Name Release
  }
} | Sort-Object Release | Format-Table PSComputerName, OS, Release
```

| 부분 | 하는 일 |
|---|---|
| `Invoke-Command` | 적어 둔 서버마다 중괄호 안의 명령을 실행한다 |
| `[pscustomobject]` | 결과 두 개를 한 줄로 묶는다 |
| `Sort-Object Release` | 낮은 버전이 위로 오게 줄을 세운다 |
| `PSComputerName` | 어느 서버의 답인지 보여 주는 칸 |

관리자 권한과 PowerShell 원격 연결이 되는 서버에서만 답이 온다. 빨간 오류가 난 서버는 빼놓지 말고 직접 들어가서 확인해야 한다. 연결이 안 되는 서버일수록 오래된 경우가 많다.

## 2단계. 프로그램이 어디에 맞춰져 있는지 본다

ASP.NET 사이트는 `web.config`에 적혀 있다. 비슷한 값이 두 군데라 자주 헷갈린다.

```xml
<system.web>
  <compilation targetFramework="4.6.2" />
  <httpRuntime targetFramework="4.6.2" />
</system.web>
```

| 위치 | 정하는 것 |
|---|---|
| `compilation` | 화면을 컴파일할 때 쓸 버전 |
| `httpRuntime` | 실행할 때 따를 동작 방식 |

눈여겨볼 건 아래쪽 `httpRuntime`이다. 서버에 4.8이 깔려 있어도 여기가 4.6.2면 많은 부분이 4.6.2 때 방식으로 움직인다. 값이 아예 없으면 4.0으로 친다. 덕분에 런타임을 올려도 옛 사이트가 대부분 그대로 돈다.

이 값을 서버보다 먼저 올리면 사고가 난다. 4.6.2만 깔린 서버에 4.8이라고 적힌 `web.config`를 배포하면 설치된 것보다 높은 버전을 가리킨다는 오류가 나면서 사이트가 열리지 않는다. 서버가 먼저, 설정은 나중이다.

## 3단계. 옮길 곳을 고른다

2016에서는 2019, 2022, 2025로 바로 업그레이드할 수 있다. 2025로 갈 때도 중간 버전을 거치지 않아도 된다. 장애 조치 클러스터로 묶인 서버는 예외라 따로 확인해야 한다.

![윈도우 서버 버전별 지원 종료일](/assets/posts/windows-server-2016-net-462-eol/03-support-end.png)

막대가 길수록 다음 이사까지 여유가 있다. 2019는 익숙하지만 2년 뒤에 같은 일을 또 해야 한다. 오래된 프로그램이 2019까지만 된다고 못 박은 게 아니라면 나는 2022나 2025를 먼저 시험해 보겠다.

방법은 크게 둘이다.

| 방법 | 좋은 점 | 걸리는 점 |
|---|---|---|
| 그 자리에서 업그레이드 | 설정과 데이터가 남는다 | 문제가 나면 백업에서 되살려야 한다 |
| 새 서버로 옮기기 | 옛 서버가 남아 되돌리기 쉽다 | 설정을 하나씩 옮겨야 한다 |

손님이 쓰는 사이트라면 나는 새 서버 쪽이다. 새 서버를 다 꾸며 놓고 시험한 뒤 주소만 바꾸고, 이상하면 주소를 되돌리면 된다. 인증서, 예약 작업, 폴더 권한, 서버에만 깔아 둔 글꼴이나 인쇄 프로그램은 옮길 때 빠지기 쉬운 것들이라 미리 적어 두는 게 좋다.

열하루 안에 다 못 옮기는 서버도 있을 것이다. 그럴 때 쓰는 게 ESU다.

- **기간:** 최대 3년, 2030년 1월 8일까지.
- **받는 것:** '긴급'과 '중요' 등급의 보안 업데이트. 새 기능과 일반 기술 지원은 없다.
- **조건:** Standard와 Datacenter가 대상이고, 라이선스에 소프트웨어 보증(SA)이나 구독이 있어야 한다.
- **비용:** 마이크로소프트 Q&A에 인용된 Azure Arc 가격은 코어 2개당 한 달에 Standard 10.50달러, Datacenter 60달러다. 공식 가격 페이지에서는 숫자를 직접 확인하지 못했으니 계산기로 다시 보는 게 맞다.

위 가격이면 가상 서버 한 대에 최소인 8코어를 잡을 때 Standard가 한 달 42달러쯤이다. 늦게 가입해도 1월 13일부터의 요금이 한꺼번에 청구되니 미룬다고 아낄 수는 없다. 2012 때와 달리 Azure 가상 서버로 옮겨도 무료가 아니라는 점도 다르다.

## 4단계. 결제하고 돌아왔더니 로그인이 풀린다면

런타임을 올린 뒤 가장 찾기 어려운 문제를 하나만 꼽으라면 이거다. 화면은 다 열리는데 결제나 외부 로그인을 거치고 돌아오면 로그인이 풀려 있거나 장바구니가 빈다.

원인은 쿠키다. 4.7.2와 4.8은 2019년 말 업데이트부터 로그인 쿠키와 세션 쿠키에 `SameSite=Lax`라는 표시를 붙인다. 다른 사이트에서 POST로 넘어올 때는 이 쿠키를 보내지 말라는 뜻이다.

![결제 화면에서 돌아올 때 세션 쿠키가 빠지는 과정](/assets/posts/windows-server-2016-net-462-eol/04-samesite.png)

1. 손님이 로그인하고 장바구니에 담는다. 브라우저는 세션 쿠키를 갖고 있다.
2. 결제 회사 화면으로 넘어가 결제한다.
3. 결제 회사가 결과를 POST로 내 사이트에 돌려준다.
4. 다른 사이트에서 온 POST라 브라우저가 쿠키를 빼고 보낸다. 내 사이트는 처음 온 손님으로 안다.

다른 사이트에서 돌아와야만 하는 쿠키라면 `web.config`에서 풀어 준다.

```xml
<system.web>
  <authentication mode="Forms">
    <forms cookieSameSite="None" requireSSL="true" />
  </authentication>
  <sessionState cookieSameSite="None" />
  <httpCookies requireSSL="true" />
</system.web>
```

`cookieSameSite="None"`은 다른 사이트에서 올 때도 쿠키를 보내라는 뜻이고, `requireSSL`은 HTTPS에서만 쓰겠다는 뜻이다. 브라우저가 둘을 함께 요구하기 때문에 HTTP로 열리는 사이트에서는 이렇게 해도 풀리지 않는다. 이미 쓰는 `forms`나 `sessionState`가 있으면 통째로 바꾸지 말고 속성만 더한다.

보호를 한 겹 푸는 일이기도 하다. 외부에서 돌아올 일이 없는 사이트라면 그대로 두는 편이 낫다. 4.6.2에서는 모르는 속성이라 런타임을 올린 다음에 넣어야 한다.

## 자주 하는 착각

- **"4.8로 올렸으니 끝났다."** 2016 위의 4.8은 윈도우와 함께 지원이 끝난다. 4.8로 올리는 건 옮기기 전에 호환성을 미리 시험하는 단계로 보면 좋다.
- **".NET 10으로 바꾸면 된다."** 이름은 비슷해도 다른 제품이다. 특히 Web Forms는 .NET 10에 없어서 다시 만드는 일에 가깝다. 12일까지 할 일이 아니다.
- **"내부망이라 괜찮다."** 밖에서 바로 닿지 않을 뿐이다. 내부 PC 한 대가 뚫리면 다음으로 노리는 게 이런 서버다.

같은 날 Visual Studio 2022도 일반 지원이 끝나고 연장 지원으로 넘어간다. 당장 못 쓰는 건 아니라서 서버부터 보면 된다.

## 나라면 이 순서로 한다

![서버마다 무엇을 할지 고르는 순서](/assets/posts/windows-server-2016-net-462-eol/05-order.png)

1. 오늘 1단계 명령으로 2016 서버를 모두 찾는다.
2. 인터넷에서 바로 닿는 서버부터 순서를 매긴다.
3. 12일까지 못 옮길 서버는 ESU 조건과 금액을 먼저 물어본다.
4. 시험 서버에서 로그인, 결제, 파일 올리기, 출력을 한 번씩 해 본다.
5. 1월 정기 업데이트를 빼먹지 않는다. 2016이 돈을 내지 않고 받는 마지막 정기 업데이트가 된다.

옮기는 데는 몇 주가 걸려도 목록 만드는 데는 한나절이면 된다. 오늘은 1번만 해도 충분하다.

## 참고

- [.NET Framework 공식 지원 정책](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-framework)
- [Microsoft Learn, .NET Framework 수명 주기 FAQ](https://learn.microsoft.com/en-us/lifecycle/faq/dotnet-framework)
- [Microsoft Learn, 2027년 지원 종료 제품](https://learn.microsoft.com/en-us/lifecycle/end-of-support/end-of-support-2027)
- [Microsoft Learn, Windows Server 2016 수명 주기](https://learn.microsoft.com/en-us/lifecycle/products/windows-server-2016)
- [Windows Server 2019](https://learn.microsoft.com/en-us/lifecycle/products/windows-server-2019), [2022](https://learn.microsoft.com/en-us/lifecycle/products/windows-server-2022), [2025](https://learn.microsoft.com/en-us/lifecycle/products/windows-server-2025) 수명 주기
- [Microsoft Learn, .NET Framework 시스템 요구 사항](https://learn.microsoft.com/en-us/dotnet/framework/get-started/system-requirements)
- [Microsoft Learn, 설치된 .NET Framework 버전 확인](https://learn.microsoft.com/en-us/dotnet/framework/install/how-to-determine-which-versions-are-installed)
- [.NET 블로그, httpRuntime targetFramework 설명](https://devblogs.microsoft.com/dotnet/all-about-httpruntime-targetframework)
- [IIS 지원 블로그, targetFramework 불일치 오류](https://techcommunity.microsoft.com/blog/iis-support-blog/configurationerrorsexception-due-to-targetframework-mismatch/3590641)
- [Microsoft Learn, Windows Server 업그레이드 개요](https://learn.microsoft.com/en-us/windows-server/get-started/upgrade-overview)
- [Microsoft Learn, ESU FAQ](https://learn.microsoft.com/en-us/lifecycle/faq/extended-security-updates)
- [Azure Arc 가격 페이지](https://azure.microsoft.com/en-us/pricing/details/azure-arc/core-control-plane/), [ESU 가격을 인용한 Q&A](https://learn.microsoft.com/en-us/answers/questions/6107909/cost-for-the-esu-support-for-windows-server-2016-i)
- [Microsoft Learn, ASP.NET의 SameSite 쿠키](https://learn.microsoft.com/en-us/aspnet/samesite/system-web-samesite)
