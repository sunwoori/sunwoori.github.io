---
title: "GLM-5.4 가중치 공개, 28개 층을 두 번 돌리는 모델"
date: 2026-12-25 08:00:00 +0900
category: AI 소식
description: "Z.ai가 12월 23일 GLM-5.4의 가중치를 공개했다. 가운데 28개 층을 두 번 실행하는 Loop Transformer 구조와 KV 캐시 처리, 외부 측정 점수와 비용, 라이선스 조건을 정리했다."
image: /assets/posts/glm-5-4-loop-transformer/01-cover.png
tags: [GLM54, Zai, 오픈웨이트, LoopTransformer, LLM, vLLM, AI소식]
---

![GLM-5.4 가중치 공개, 28개 층을 두 번 돌리는 모델](/assets/posts/glm-5-4-loop-transformer/01-cover.png)

Z.ai가 12월 23일 GLM-5.4의 가중치를 Hugging Face에 올렸다. 11월 말부터 자체 서비스에서 먼저 쓰던 모델인데, 이제 파일을 직접 받을 수 있게 됐다. 파라미터가 754B라 내 PC에서 돌릴 물건은 아니다. 그래도 구조가 특이해서 vLLM 쪽 설명을 따라가며 정리해 봤다.

## 저장된 층은 78개, 실행되는 층은 106개

보통은 층을 한 번씩 차례로 지나간다. GLM-5.4는 앞쪽 26층을 지난 뒤 가운데 28층을 두 번 돌고, 뒤쪽 24층으로 나간다. Z.ai는 이 구조를 Loop Transformer라고 부른다.

![저장된 78층과 실제로 실행되는 106층 비교](/assets/posts/glm-5-4-loop-transformer/02-loop-layers.png)

흐름만 코드로 옮기면 이렇다. 이해를 돕기 위해 줄인 것이고 실제 구현은 아니다.

```python
def decode(x):
    for layer in prelude:        # 26층
        x = layer(x)
    for cycle in range(2):       # 같은 28층을 두 번
        for layer in loop_block:
            x = layer(x, cycle)  # 섞는 비율은 통과마다 다르다
    for layer in coda:           # 24층
        x = layer(x)
    return x
```

두 번째 통과는 첫 번째와 같은 가중치를 쓴다. 파일 크기는 그대로인데 계산은 106층만큼 한다. 메모리를 아끼는 대신 연산을 더 쓰는 선택으로 읽힌다.

## 캐시까지 두 배로 늘지는 않는다

층을 더 돌면 KV 캐시도 그만큼 늘어날 것 같은데, 여기에 장치가 하나 있다. 두 번째 통과는 첫 번째 통과가 만든 캐시를 다시 읽고, 자기 몫으로는 최근 128토큰만 담는다. 긴 문맥에서 어느 토큰을 볼지 고르는 작업도 첫 번째 결과를 재사용한다.

![두 번째 통과의 KV 캐시를 전부 저장할 때와 128토큰만 저장할 때 비교](/assets/posts/glm-5-4-loop-transformer/03-kv-cache.png)

문맥 길이가 약 105만 토큰이니, 28층 몫을 전부 저장했다면 캐시가 36%쯤 더 필요했을 것이다. 층 수로만 따진 내 계산이다.

그래도 가중치만 약 780GB다. vLLM 레시피는 GPU당 메모리가 288GB인 GB300 네 장짜리 구성을 권한다. 정식 버전에는 아직 지원이 들어가지 않아 nightly나 전용 이미지를 써야 한다.

## 점수와 비용은 따로 봐야 한다

Z.ai는 2T~3T 파라미터 모델에 견줄 만하다고 말한다. 외부 평가인 Artificial Analysis의 Intelligence Index에서는 max 설정이 37점이다. 하루 앞서 발표된 Kimi K3.2 Flash는 44점이다.

![GLM-5.4와 Kimi K3.2 Flash의 점수, 비용, 속도 비교표](/assets/posts/glm-5-4-loop-transformer/04-benchmark.png)

비용 차이는 더 크다. 과제 하나를 처리하는 데 GLM-5.4 max는 6.57달러가 들었다. 출력은 과제당 약 8만 7천 토큰이라 단가를 곱하면 0.4달러가 안 된다. 나머지는 대부분 입력에서 나온 셈이다. 에이전트처럼 같은 문맥을 반복해서 보내는 작업이라면 출력 단가보다 캐시 입력 단가(100만 토큰당 0.26달러)를 먼저 볼 만하다.

나은 점도 있다. AA-Omniscience의 환각 없는 응답 비율은 88%로 높은 편이다. 대신 같은 시험의 정답률은 26%다. 모르는 문제에 억지로 답하는 일이 적은 쪽에 가깝다.

## 라이선스는 MIT가 아니다

수정, 배포, 판매를 넓게 허용하지만 조건이 하나 붙는다. 모델 API를 파는 사업을 하고 계열사 합산 매출이 연속 12개월 동안 10억 달러를 넘으면, 상업적으로 쓰기 전에 Z.ai의 보안 심사를 통과해야 한다.

![GLM-5.4 라이선스의 보안 심사 조항이 적용되는 경우](/assets/posts/glm-5-4-loop-transformer/05-license.png)

이 기준은 처음 올라온 파일에서 100억 달러였는데, 약 네 시간 뒤 커밋에서 10억 달러로 바뀌었다. 대부분의 개발팀에는 해당하지 않겠지만, 오픈 웨이트 모델을 도입할 때 라이선스 파일을 커밋 해시와 함께 남겨 둘 이유로는 충분하다.

직접 써 본다면 서버부터 알아보기보다 API로 평소 하던 작업 몇 개를 돌려 보고, `reasoning_effort`를 low와 max로 바꿔 가며 비용부터 재 보겠다.

## 참고

- [Hugging Face, zai-org/GLM-5.4](https://huggingface.co/zai-org/GLM-5.4)
- [GLM-5.4 License](https://huggingface.co/zai-org/GLM-5.4/blob/main/LICENSE)
- [vLLM 블로그, GLM-5.4 on vLLM](https://vllm.ai/blog/2026-12-23-glm54-day0)
- [vLLM Recipes, GLM-5.4](https://recipes.vllm.ai/zai-org/GLM-5.4)
- [Artificial Analysis, GLM-5.4](https://artificialanalysis.ai/models/glm-5-4)
- [Artificial Analysis, Kimi K3.2 Flash와 GLM-5.4 비교](https://artificialanalysis.ai/models/comparisons/kimi-k3-2-flash-vs-glm-5-4)
- [Forkast, 라이선스 기준 변경](https://forkast.news/glm-5-4-weights-and-the-licenses-1b-maas-threshold/)
- [Flavio Copes, GLM-5.4 open weights](https://flaviocopes.com/glm-5-4/)
