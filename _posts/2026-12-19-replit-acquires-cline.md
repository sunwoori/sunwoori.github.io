---
title: "Replit의 Cline 인수, Cline 사용자가 1월 15일 전에 할 일"
date: 2026-12-19 10:15:00 +0900
category: AI 소식
description: "Replit이 Cline을 인수했다. 확장과 CLI는 오픈소스로 남지만 크레딧과 ClinePass는 2027년 1월 15일에 끝난다. 일정, 남는 것과 끝나는 것, 제공자 옮기는 방법을 정리했다."
image: /assets/posts/replit-acquires-cline/01-cover.png
tags: [Replit, Cline, AI코딩도구, 코딩에이전트, VSCode, 오픈소스, 로컬LLM]
---

![Replit의 Cline 인수, 1월 15일 전에 할 일](/assets/posts/replit-acquires-cline/01-cover.png)

VS Code에서 Cline을 쓰고 있다면 이번 소식은 그냥 넘기기 어렵다. 12월 16일 Replit이 Cline을 인수했다고 발표했고, 같은 날 Cline 쪽은 계정 기반 서비스를 정리한다고 알렸다. 확장 프로그램이 없어지는 건 아니다. 다만 Cline 계정으로 크레딧이나 ClinePass를 써 왔다면 날짜를 하나 기억해 둬야 한다. 2027년 1월 15일이다.

## 무슨 일이 있었나

Replit 발표에 따르면 이번이 Replit의 네 번째이자 가장 큰 인수다. 가격은 공개하지 않았다. Cline 팀 전원이 바로 Replit에 합류한다. 회사가 밝힌 Cline 숫자는 다운로드 1,500만 회 이상, 하루 사용자 10만 명 이상이고, Samsung, SAP, Oracle 엔지니어링 팀이 쓰고 있다고 한다.

Replit이 원하는 건 기업 쪽이다. Replit은 클라우드에서 돌아가는 회사인데, Cline은 고객 회사 안에서, 고객이 고른 모델로 에이전트를 돌릴 수 있다. 사장 Michele Catasta도 "기업이 AI 에이전트를 안전하게 배포하도록 돕겠다"는 쪽으로 설명했다. 둘이 서로 비어 있는 부분을 채우는 그림이라 인수 자체는 이해가 된다.

## 남는 것과 끝나는 것

![일정: 12월 16일 인수 발표, 1월 15일 크레딧·ClinePass 종료, 2월 12일까지 계정 데이터 삭제](/assets/posts/replit-acquires-cline/02-timeline.png)

Cline 공식 문서의 ‘Joining Replit’ 안내를 보면 일정은 이렇다.

- 12월 16일: 신규 가입이 닫혔다. 기존 계정 로그인은 되지만 크레딧 구매, ClinePass 시작, 조직 생성이 안 된다. 자동 갱신과 자동 충전도 멈췄고 Cline Cloud 작업은 더 이상 지원하지 않는다.
- 2027년 1월 15일: 남은 크레딧과 ClinePass가 끝난다. Cline 제공자로 돌던 작업은 멈추고 다른 제공자를 고르라는 안내가 뜬다. 로그인과 대시보드도 이날 닫힌다.
- 2027년 2월 12일까지: 계정 데이터를 지운다. 법적으로 보관해야 하는 것은 예외다.

![계속 쓸 수 있는 것과 1월 15일에 끝나는 것](/assets/posts/replit-acquires-cline/03-keep-end.png)

반대로 VS Code 확장, JetBrains 플러그인, CLI, 데스크톱 앱은 그대로 쓴다. Apache 2.0 라이선스도 유지한다고 Replit과 Cline 둘 다 못 박았다. 작업 기록과 설정, 저장한 API 키는 내 컴퓨터에 있으니 영향이 없다. 내 키로 Anthropic이나 OpenAI, Gemini를 붙여 쓰던 사람은 사실상 달라지는 게 거의 없다.

## 옮기는 방법

크레딧이나 ClinePass를 쓰던 사람만 손을 대면 된다. 문서에 나온 선택지는 네 가지다. 이미 가진 API 키를 붙이거나, OpenRouter, Vercel AI Gateway를 쓰거나, Ollama·LM Studio로 로컬 모델을 돌리는 것이다.

![CLI에서 제공자 바꾸기: cline auth, cline local](/assets/posts/replit-acquires-cline/04-terminal.png)

VS Code와 JetBrains에서는 설정 톱니를 눌러 API Provider를 바꾸고 키를 넣으면 된다. CLI는 `cline auth`에서 Bring your own provider를 고르거나, 로컬 모델이면 `cline local`을 쓴다. OpenRouter의 무료 모델은 하루 요청 수 제한이 있어서 긴 작업을 돌리면 금방 막힐 수 있다고 문서에 적혀 있다. 로컬 모델은 권장 모델 중 가장 작은 것도 메모리를 10GB쯤 먹는다니 노트북에서는 한 번 돌려 보고 정하는 게 낫겠다.

하나 놓치기 쉬운 게 있다. 확장을 업데이트하지 않으면 바뀐 안내가 보이지 않고, 1월 15일 이후에 이유 없이 실패한다고 한다. 지금 업데이트해 두는 게 제일 싸게 먹힌다.

## 하네스 이야기는 조금 걸러 듣는다

![Terminal-Bench 2.1, 하네스만 바꿨을 때 77.5%에서 88.8%](/assets/posts/replit-acquires-cline/05-bench.png)

Replit은 발표에서 같은 오픈 웨이트 모델로 하네스만 Cline 것으로 바꿨더니 Terminal-Bench 2.1 점수가 77.5%에서 88.8%로 올랐다고 했다. 모델이 아니라 도구 호출과 컨텍스트를 다루는 바깥 껍데기만으로 이만큼 차이가 난다는 주장이다. 체감상 그럴 법하다고 생각하지만, 어떤 모델인지와 실험 조건이 공개되지 않은 회사 내부 평가라서 숫자 자체는 참고 정도로만 본다.

개인적으로는 오픈소스로 남는다는 약속이 이번 발표에서 가장 중요한 줄이었다. 계정 서비스가 사라지는 건 불편하지만, 내 키와 내 모델로 쓰던 방식은 그대로 남는다. 크레딧을 쓰던 사람이라면 1월 중순 전에 제공자만 바꿔 두면 된다.

## 참고

- [Replit acquires Cline (Replit 발표)](https://replit.com/news/replit-acquires-cline)
- [Cline is joining Replit (Cline 안내)](https://cline.bot/announcement)
- [Joining Replit (Cline 문서)](https://docs.cline.bot/joining-replit.md)
- [Replit acquires Cline to expand enterprise AI deployment options (Unite.AI)](https://www.unite.ai/replit-acquires-cline-to-expand-enterprise-ai-deployment-options/)
