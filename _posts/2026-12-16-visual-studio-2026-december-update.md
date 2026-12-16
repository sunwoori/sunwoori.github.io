---
title: "Visual Studio 2026 12월 업데이트, 18.13에서 써 볼 기능"
date: 2026-12-16 10:00:00 +0900
category: 개발
description: "Visual Studio 2026 18.13(December Update)에서 Git, HTTP 파일, 디버거, Markdown 편집 쪽 변경을 실제로 쓸 만한 것 위주로 정리했다."
image: /assets/posts/visual-studio-2026-december-update/01-cover.png
tags: [VisualStudio2026, VisualStudio, Git, HTTP파일, 디버깅, CSharp, 개발도구]
---

![Visual Studio 2026 12월 업데이트 대표 이미지](/assets/posts/visual-studio-2026-december-update/01-cover.png)

Visual Studio 2026의 12월 업데이트(18.13.0)가 12월 8일에 나왔다. 엿새 뒤인 14일에는 IIS Express 보안 취약점을 고친 18.13.1이 따로 나왔으니, 아직 18.12에 머물러 있다면 한 번에 18.13.1까지 올리는 게 낫다.

릴리스 노트에 항목이 꽤 많은데, 매일 C# 코드를 만지는 입장에서 손이 갈 만한 것만 골라 봤다.

## Git: 스테이징한 것만 stash

제일 반가운 건 Stash Staged Only다. 커밋하려고 스테이징까지 해 둔 상태에서 급한 수정이 끼어들면, 예전엔 전부 stash하거나 커밋 메시지 대충 적고 넘어가곤 했다. 이제는 스테이징한 변경만 stash로 치우고 나머지 작업 트리는 그대로 둘 수 있다. 명령줄의 `git stash push --staged`와 같은 동작이고, Git 2.35 이상이 있어야 한다.

![Stash Staged Only 동작 도식](/assets/posts/visual-studio-2026-december-update/02-stash-staged.png)

같은 Git 창에는 로컬 변경을 PR처럼 검토하는 기능도 들어왔다. 마지막 커밋 이후 바뀐 내용을 PR 리뷰 화면처럼 보고 줄마다 댓글을 달 수 있고, 그 댓글을 Copilot에게 넘겨 고치게 할 수도 있다. 혼자 작업할 때 푸시 전에 한 번 훑어보는 용도로 써 볼 생각이다.

## .http 파일이 조금 더 쓸 만해졌다

Postman을 안 켜고 `.http` 파일로 API를 찔러 보는 편인데, 이번에 GraphQL 요청을 바로 보낼 수 있게 됐다. 헤더에 `X-Request-Type: graphql`을 붙이고 본문에 쿼리를 적으면 된다.

![.http 파일 GraphQL 요청 예시](/assets/posts/visual-studio-2026-december-update/03-http-graphql.png)

사내 API처럼 Windows 인증을 쓰는 곳도 `Authorization: Negotiate`나 `NTLM`으로 요청할 수 있게 됐다. 공백이나 유니코드가 들어간 URL을 읽기 쉬운 형태로 적을 수 있고, 변수 안에 변수를 넣는 중첩 해석도 된다. 환경별로 호스트와 경로를 조합하던 파일이 조금 짧아질 것 같다.

## 디버거 쪽 작은 개선

크게 눈에 띄진 않지만 자주 쓰는 곳이라 체감이 있다. Watch 창의 최상위 식을 `Alt`+`Shift`+위/아래 화살표로 옮기거나 끌어서 순서를 바꿀 수 있고, `Ctrl`을 누른 채 끌면 복사된다. 비슷한 식을 조금씩 바꿔 가며 볼 때 편하다.

![디버거 개선 정리 표](/assets/posts/visual-studio-2026-december-update/04-debugger.png)

Just My Code는 Exception Settings 도구 모음에서 바로 켜고 끌 수 있게 됐다. 라이브러리 안에서 던지는 예외까지 잡아 보고 싶을 때 옵션 창을 뒤지지 않아도 된다. Copilot이 디버깅 중에 평가한 식은 Autos 창에 스택 프레임별로 묶여서 나온다.

## 그 밖에

Markdown 편집이 꽤 나아졌다. 로컬 링크에서 `F12`로 해당 문서로 이동하고, `Alt`+`F12`로 미리보기를 띄운다. 클립보드 이미지를 붙여넣으면 상대 경로 이미지 링크가 들어가고, `Ctrl`+`B`, `Ctrl`+`I`로 굵게와 기울임도 된다. README를 VS 안에서 고치는 일이 많아서 이건 바로 쓸 것 같다.

Copilot Chat에는 실행 중인 작업에 Steer로 지시를 덧붙이는 기능이 생겼고, AI Customization 메뉴에서 사용자 지정 에이전트와 `copilot-instructions.md` 지침 파일을 만들 수 있다. 솔루션 탐색기에서 파일을 우클릭해 Open in File Explorer를 누르면 그 파일이 선택된 채로 탐색기가 열린다. 사소한데 은근히 자주 찾던 기능이다.

![18.13에서 먼저 켜 볼 기능 요약](/assets/posts/visual-studio-2026-december-update/05-summary.png)

## 정리

새 기능만 보면 큰 변화는 없는 업데이트지만, Git과 `.http` 파일 쪽은 매일 쓰는 흐름을 조금씩 줄여 준다. 올린다면 18.13.0에서 멈추지 말고 보안 수정이 들어간 18.13.1까지 받아 두자. IIS Express로 로컬 디버깅을 하고 있다면 특히 그렇다.

## 참고

- [Visual Studio 2026 release notes (Microsoft Learn)](https://learn.microsoft.com/en-us/visualstudio/releases/2026/release-notes)
