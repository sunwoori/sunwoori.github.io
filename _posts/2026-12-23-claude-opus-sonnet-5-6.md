---
title: "Claude Opus·Sonnet 5.6, 가격은 두고 코딩 점수를 올렸다"
date: 2026-12-23 08:00:00 +0900
category: AI 소식
description: "Anthropic이 12월 21일 Claude Opus 5.6과 Sonnet 5.6을 함께 공개했다. 이전 버전 대비 코딩 점수, 다른 모델과의 Terminal-Bench 비교, 가격, thinking이 항상 켜지면서 API에서 바꿔야 할 부분을 정리했다."
image: /assets/posts/claude-opus-sonnet-5-6/01-cover.png
tags: [Claude, ClaudeOpus, ClaudeSonnet, Anthropic, LLM, AI코딩, AI소식]
---

![Claude Opus·Sonnet 5.6, 가격은 두고 코딩 점수를 올렸다](/assets/posts/claude-opus-sonnet-5-6/01-cover.png)

12월 21일 Anthropic이 Claude Opus 5.6과 Sonnet 5.6을 한꺼번에 내놨다. 모델 ID는 `claude-opus-5-6`, `claude-sonnet-5-6`이다. API 가격은 5.5 때와 같고, Opus 5.5와 Sonnet 5.5도 계속 쓸 수 있다. 무료 플랜의 기본 모델은 Sonnet 5.6으로 바뀌었다.

발표문에서 가장 먼저 본 건 코딩 수치였다. 같은 조건에서 이전 버전과 차이가 꽤 크다.

## 5.5와 같은 조건으로 비교

FrontierCode 2.0을 Medium effort로 돌렸을 때 Opus 5.6은 56%, Opus 5.5는 31%였다. Sonnet은 15%에서 47%로 올랐다. Sonnet 5.6을 Low effort로 낮춰도 42%가 나오고, 이때 비용은 $0.48이었다고 한다.

![FrontierCode 2.0 Medium effort 기준 5.5와 5.6 비교](/assets/posts/claude-opus-sonnet-5-6/02-frontiercode.png)

Artificial Analysis Intelligence Index도 Medium effort 기준 Opus가 45에서 59로, Sonnet이 28에서 49로 올랐다. Opus 5.6은 Max effort에서 65까지 나온다. 다만 이 비교는 모두 Anthropic이 발표에 실은 수치라서, 외부 측정이 쌓이면 다시 볼 생각이다.

## 다른 모델과 나란히 놓으면

터미널에서 일하는 에이전트 작업을 보는 Terminal-Bench 4.1에서 Opus 5.6은 73.0%, Sonnet 5.6은 67.9%였다. 같은 표에서 GPT-6.3 Astra는 67.3%, Gemini 4 Neon은 65.2%다. Sonnet이 Astra와 비슷한 자리에 온 셈이다.

![Terminal-Bench 4.1 모델별 점수](/assets/posts/claude-opus-sonnet-5-6/03-terminal-bench.png)

모든 항목에서 앞선 건 아니다. 업무 자동화를 보는 AutomationBench 1.5는 Gemini 4 Neon이 71.0%로 Opus 5.6(63.0%)보다 높았다. 보안 쪽에서는 한 파트너 테스트에서 알려진 취약점 중 75.4%를 찾아냈는데(Opus 5.5는 46%), 오탐도 늘었다고 적혀 있다.

## 가격과 비용

100만 토큰당 Opus 5.6은 입력 $4, 출력 $20, Sonnet 5.6은 $2와 $10이다. 최대 2.5배 빠른 Opus 5.6 Fast mode는 $8, $40이고 Google Cloud에서 먼저 열렸다.

![Claude Platform 가격표](/assets/posts/claude-opus-sonnet-5-6/04-price.png)

단가는 같아도 쓰는 양은 달라질 수 있다. Sonnet 5.6은 더 꼼꼼하게 보려고 도구를 더 많이 불러오고, Claude Code 기본 effort에서 5.5보다 약 10% 더 든다고 한다. 비용이 신경 쓰이면 effort를 Low로 낮추라는 게 Anthropic의 안내다.

## API에서 바꿔야 할 부분

이번 버전부터 thinking이 항상 켜져 있다. `thinking={"type": "disabled"}`나 `budget_tokens`를 지정하는 예전 방식은 400 오류가 난다. 생각하는 양은 `output_config`의 effort(low, medium, high, xhigh, max)로 정하고, 기본값은 medium이다.

![Sonnet 5.6을 Low effort로 부르는 Python 코드](/assets/posts/claude-opus-sonnet-5-6/05-code.png)

Sonnet 5.5를 thinking 없이 쓰던 코드라면 모델 ID를 바꾸고, effort를 low로 두고, `max_tokens`를 넉넉히 올리는 게 마이그레이션 안내의 요지다. thinking을 끄는 옵션이 남아 있는 코드가 있다면 모델만 바꿨다가 바로 오류를 만나게 된다.

내 쪽에서 바로 해 볼 일은 모델 ID를 바꾸기 전에 `thinking` 옵션을 쓰는 곳을 찾아 정리하는 것이다. 그다음 Low와 Medium effort에서 평소 하던 작업의 결과와 토큰 사용량을 같이 비교해 보려 한다. 점수가 오른 만큼 실제 작업에서도 차이가 나는지는 그 뒤에 판단하면 된다.

## 참고

- [Anthropic, Claude Opus 5.6 and Sonnet 5.6 (2026.12.21)](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6)
- [Claude Platform Docs, 마이그레이션 가이드](https://platform.claude.com/docs/en/models/opus-5-5/migration-guide)
