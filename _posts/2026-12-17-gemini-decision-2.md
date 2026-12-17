---
title: "Gemini Decision 2 공개, 글 대신 확률로 답하는 모델"
date: 2026-12-17 10:15:00 +0900
category: AI 소식
description: "문장을 쓰지 않고 보기마다 확률만 돌려주는 Gemini Decision 2. 동작 방식, 질문 유형 세 가지, Decision 1에서 옮길 때 다시 볼 것을 정리했다."
image: /assets/posts/gemini-decision-2/01-cover.png
tags: [GeminiDecision2, Gemini, 구글AI, AI소식, LLM, AIAPI, 분류모델]
---

구글이 12월 15일 Gemini Decision 2를 내놨다. 이름에 Gemini가 붙어 있지만 채팅용 모델은 아니다. 문장을 쓰지 않고, 미리 정해 둔 질문에 대해 보기마다 확률만 돌려준다. 지난달 나온 Decision 1의 후속이고, 이미 쓰고 있다면 모델 이름을 `gemini-decision-2`로 바꾸는 것으로 옮겨 갈 수 있다.

![Gemini Decision 2 대표 이미지](/assets/posts/gemini-decision-2/01-cover.png)

## 어떻게 동작하나

입력 하나(문서, 이미지, 오디오, 영상, PDF)를 주고, 그 입력에 대한 질문을 1개에서 1,000개까지 한 요청에 묶어 보낸다. 입력과 질문을 합쳐 262,144토큰까지 들어간다. 응답에는 질문 키마다 확률과 confidence 값이 담기고, 출력 토큰은 항상 0이다.

범용 LLM에 "예 아니면 아니오로만 답해"라고 시키고 그 답을 파싱하는 방식은 가끔 형식이 깨진다는 게 문제였다. 이 모델은 애초에 글을 만들지 않으니 그 걱정은 없다. 대신 확률을 받아서 어디서 끊을지는 직접 정해야 한다.

![입력, 질문 묶음, answers로 이어지는 처리 흐름](/assets/posts/gemini-decision-2/02-flow.png)

## 질문 유형은 세 가지

`noul`은 예/아니오 질문이고 yes일 확률 하나를 준다. `choice`는 2~255개 보기 중 하나를 고르는 질문으로, 고른 보기와 보기별 확률(합이 1)을 준다. `score`는 순서가 있는 2~255단계 평가인데, 확률로 가중한 평균 단계를 주기 때문에 2.4 같은 소수가 나올 수 있다.

문서에서 눈에 띈 부분이 있다. `choice` 보기는 JSON에 적은 순서와 상관없이 키 이름의 UTF-8 바이트 순으로 정렬되고, 동률이면 앞선 키가 이긴다. 그리고 맞는 보기가 하나도 없어도 확률은 어딘가로 나뉜다. 그래서 `other` 같은 보기를 하나 두는 편이 안전해 보인다.

![noul, choice, score 질문 유형과 돌려받는 값](/assets/posts/gemini-decision-2/03-question-types.png)

## 요청은 이런 모양

계약서 PDF 하나에 서명 여부, 계약 종류, 해지 조항 위험도를 한 번에 묻는다면 대략 이렇게 생겼다. 구조만 보이려고 줄인 예시다.

```json
{
  "model": "gemini-decision-2",
  "input": [ "<contract.pdf>" ],
  "questions": {
    "signed":   { "type": "noul",   "instructions": "Signed by both parties?" },
    "doc_type": { "type": "choice", "instructions": "Which kind of agreement?",
                  "criteria": { "nda": "", "sow": "", "other": "" } },
    "risk":     { "type": "score",  "instructions": "How risky is the termination clause?" }
  }
}
```

`score`는 실제로는 낮은 단계부터 높은 단계까지 criteria를 채워야 한다. SDK로 부를 때는 3.2 이상 버전과 `v1beta` API 버전이 필요하다.

![계약서 PDF에 질문 세 개를 던지는 요청 JSON](/assets/posts/gemini-decision-2/04-request.png)

## 숫자로 보면

구글은 Artificial Analysis Decision Index에서 79점으로 공동 1위이고, 이전보다 13점 올랐다고 밝혔다. API 응답 지연은 처음부터 끝까지 120~170ms다.

가격은 입력 100만 토큰당 0.10달러로 Decision 1과 같고, 출력은 0달러다. 여러 질문이 같은 입력을 쓰면 그 입력은 요청당 한 번만 과금된다. Google AI Studio에는 무료 등급도 있다.

구글은 PDF 계약서 100건을 1초 안에 확인해 97건은 서명됨, 3건은 미서명으로 골라낸 시연도 보여 줬다. 구글이 고른 예시라서, 내 데이터에서도 그만큼 나오는지는 따로 확인해 봐야 한다.

## Decision 1에서 옮길 때

![Decision 1에서 2로 옮길 때 다시 볼 항목](/assets/posts/gemini-decision-2/05-migration.png)

모델 이름만 바꾸면 돌아가긴 하는데 결과를 그대로 믿으면 곤란하다. `noul` 값 범위가 0.01~0.99에서 0~1로 넓어졌다. 범위를 가정하고 짠 검사 코드가 있으면 지워야 한다. 확률 자체도 달라졌으니 Decision 1에서 맞춘 임계값은 질문 유형별로 실제 트래픽의 라벨로 다시 맞추는 게 맞다.

`score`의 confidence 계산 방식도 바뀌었다. 예전처럼 가장 높은 단계의 확률이 필요하면 `probabilities`에서 최댓값을 직접 구하면 된다. 하나 더, 같은 요청에 함께 묶은 질문을 넣고 빼는 것만으로 값이 조금 흔들릴 수 있다고 한다. 임계값을 빡빡하게 잡는다면 운영에서 쓰는 질문 묶음 그대로 보정하는 게 좋겠다.

## 쓰기 전에 걸리는 점

Google Cloud 쪽은 아직 공개 미리보기 단계이고 데이터 상주에 대한 약속이 없다. 고객 관리 암호화 키, 배치 작업, 함수 호출도 지원하지 않는다. AI Studio 쪽도 context caching과 Batch API는 안 된다.

분류, 라우팅, 콘텐츠 검수처럼 답이 정해진 일에 생성형 모델을 쓰던 자리라면 먼저 넣어 볼 만하다고 본다. 다만 확률 하나로 환불이나 권한 변경 같은 일을 곧바로 처리하는 구조라면 사람이 한 번 보는 단계는 남겨 두고 싶다. 임계값 보정은 어느 쪽이든 피할 수 없는 숙제다.

## 참고

- [Gemini Decision 2 발표](https://blog.google/innovation-and-ai/models-and-research/gemini-models/gemini-decision-2/) (Google 블로그)
- [Decisions API 문서](https://aistudio.google.com/docs/decisions-api) (Google AI Studio)
- [Google Releases Gemini Decision 2](https://www.unite.ai/google-releases-gemini-decision-2-for-probability-based-ai-decisions/) (Unite.AI)
