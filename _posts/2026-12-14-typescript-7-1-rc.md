---
title: "TypeScript 7.1 RC 정리: 돌아온 API와 Vue·Svelte 타입 검사"
date: 2026-12-14 10:15:00 +0900
category: 개발
description: "Go 컴파일러에 다시 생긴 API, Vue·Svelte 파일을 위한 content mapper, 새 문법과 올리기 전 확인할 것."
image: /assets/posts/typescript-7-1-rc/01-cover.png
tags: [TypeScript, TypeScript71, 타입스크립트, 웹개발, 프론트엔드, Vue, WebAssembly]
---

![TypeScript 7.1 RC 대표 이미지](/assets/posts/typescript-7-1-rc/01-cover.png)

TypeScript 7.0이 7월에 Go로 다시 짠 컴파일러로 나왔을 때 속도는 반가웠지만 걸리는 게 하나 있었다. 프로그래밍 API가 없었다. 린터나 에디터 플러그인처럼 컴파일러를 라이브러리로 쓰는 도구는 6.0에 남아야 했고, Vue·Svelte·Astro 파일을 쓰는 프로젝트는 에디터 지원 때문에 7로 넘어가기 어려웠다.

12월 4일 나온 7.1 RC는 그 빈자리를 채우는 버전이다. 팀은 2주 안에 정식판을 낼 계획이고, 그때까지는 큰 버그 수정 말고는 거의 바뀌지 않을 거라고 밝혔다. 정리해 둘 만한 변화만 골랐다.

## 검사 시간이 한 번 더 줄었다

7.0은 전체 빌드 기준으로 6.0보다 대략 8~12배 빨랐다. 7.1 RC는 거기서 또 줄었다. 발표에 실린 측정(`--noEmit`, 검사 스레드 4개)에서 mui-docs는 19.1초에서 8.77초로 2.2배 빨라졌고 메모리는 49.2% 줄었다. 나머지 프로젝트는 1.2~1.4배, 메모리는 26.6~29.0% 감소였다.

![타입 검사 시간 비교](/assets/posts/typescript-7-1-rc/02-check-time.png)

mui-docs만 유독 폭이 큰 이유는 발표에 따로 나와 있지 않다. 그래서 내 프로젝트도 두 배가 될 거라고 기대하기보다 1.3배 안팎을 기준으로 잡는 게 맞아 보인다. CI 러너 사양이 빠듯한 팀에는 속도보다 메모리가 4분의 1 넘게 줄어든 쪽이 더 반가울 수도 있다.

## API가 다시 생겼다, 다만 모양이 다르다

![7.1 API 진입점](/assets/posts/typescript-7-1-rc/03-api.png)

7.1 API는 진입점이 여러 개로 나뉜다. `typescript/sync`, `typescript/async`, `typescript/fs`, `typescript/ast`, `typescript/ast/is`, `typescript/ast/factory`가 있고 `typescript/wasm`은 실험 기능이다. 증분 업데이트가 되는 스냅샷과 가상 파일 시스템 도우미도 들어갔다. API 객체와 Program 객체가 Disposable이라 `using`으로 정리할 수 있다는 점도 눈에 띈다.

다만 6.0 API를 그대로 되살린 것은 아니다. 7.0 발표 때부터 새롭고 다른 API가 될 거라고 예고했었다. 린터나 코드 생성기처럼 컴파일러 API를 쓰는 도구는 도구 쪽 수정이 있어야 7.1에서 돌아가니, 쓰는 도구마다 지원 소식을 확인해야 한다.

## Vue·Svelte 파일을 위한 content mapper

content mapper는 .vue, .svelte, .astro, .mdx 같은 파일을 TypeScript가 읽을 수 있는 가상 코드로 바꿔 주는 연결점이다. 바뀐 코드의 각 영역이 원본의 어디에 해당하는지 대응표를 함께 갖고 있어서, 오류가 원래 파일 위치로 표시된다. 이 일은 Volar 같은 도구가 맡는다.

![content mapper 흐름](/assets/posts/typescript-7-1-rc/04-content-mapper.png)

설정은 tsconfig.json에 확장자별로 등록하고, 명령줄에서 쓸 때는 `--runExternalCode` 플래그를 켜야 한다. 컴파일 중에 외부 코드를 실행하는 일이니 명시적으로 켜게 한 건 납득이 간다.

Vue와 Svelte는 시제품이나 구현이 있다고 한다. 그런데 RC 발표 시점에 Vue용 패키지는 아직 npm에 올라오지 않았다. Vue 프로젝트라면 정식판과 함께 패키지가 나오는지 보고 움직이는 편이 안전하겠다.

## 새 문법 두 가지

하나는 앰비언트 모듈 선언에 import 속성을 붙이는 기능이다. `with { type: "css" }`처럼 속성별로 모듈을 선언해 두면, 그 속성으로 가져온 값의 타입이 선언한 대로 잡힌다. 이 선언은 TypeScript에 들어 있지 않아서 프로젝트에서 직접 써 넣어야 한다.

![새 문법 예제 코드](/assets/posts/typescript-7-1-rc/05-syntax.png)

다른 하나는 import source다. 모듈 코드가 실행되기 전 단계의 모듈 객체를 받아 오는 문법인데, WebAssembly에서는 이 값이 `WebAssembly.Module`이라 `WebAssembly.instantiate`에 바로 넘길 수 있다. 기본 가져오기 형태로만 쓸 수 있고, module 설정이 esnext, nodenext, preserve 중 하나여야 한다.

이 밖에 `--target es2026`과 그에 맞는 lib, esnext 쪽에 `Promise.allKeyed`와 `Iterator.zip` 같은 메서드도 추가됐다.

## 올리기 전에 볼 것

깨질 수 있는 변경도 있다. 분배 조건부 타입 검사가 엄격해져서 전에는 통과하던 제네릭 코드가 제약 조건 오류를 낼 수 있다. 직접 만든 유틸리티 타입이 많은 코드라면 여기서 걸릴 가능성이 크다. 새로 생성한 DOM 타입 때문에 검사 결과가 달라질 수 있다는 언급도 있다.

![올리기 전 확인 항목](/assets/posts/typescript-7-1-rc/06-checklist.png)

시험해 보려면 `npm install -D typescript@rc`로 설치하면 된다. 나라면 정식판을 기다리는 동안 별도 브랜치에서 RC로 타입 검사만 돌려 보고 오류 목록을 먼저 뽑아 두겠다. 정식판이 나온 날 할 일이 그만큼 줄어든다.

---

참고

- [Announcing TypeScript 7.1 RC](https://devblogs.microsoft.com/typescript/announcing-typescript-7-1-rc/) (Microsoft TypeScript 블로그, 2026-12-04)
- [Announcing TypeScript 7.0](https://devblogs.microsoft.com/typescript/?p=5246) (Microsoft TypeScript 블로그, 2026-07-08)
{: .refs}
