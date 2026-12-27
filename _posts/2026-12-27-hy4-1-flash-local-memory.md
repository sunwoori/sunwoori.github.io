---
title: "Hy4.1 flash 공개, 집에서 돌리려면 메모리부터 본다"
date: 2026-12-27 08:00:00 +0900
category: AI 소식
description: "텐센트가 12월 24일 Hy4.1 flash 가중치를 공개했다. 활성 파라미터는 12B지만 전체는 220B다. 로컬에서 돌릴 때 필요한 메모리, 이름만 같은 Q4_K_M 파일, 모델 ID가 그대로인 API 교체, 라이선스 조건을 정리했다."
image: /assets/posts/hy4-1-flash-local-memory/01-cover.png
tags: [AI, LLM, Hy4.1flash, 텐센트, 오픈웨이트, GGUF, llamacpp, 양자화]
---

![Hy4.1 flash 공개, 집에서 돌리려면 메모리부터 본다](/assets/posts/hy4-1-flash-local-memory/01-cover.png)

"활성 파라미터 12B"라는 말만 보면 그래픽카드 한 장으로도 될 것 같다. 텐센트가 12월 24일 가중치를 공개한 Hy4.1 flash 얘기다. 그런데 허깅페이스 저장소를 열어 보면 원본이 440GB, 텐센트가 같이 올린 INT4 버전도 215GB다.

직접 돌려 본 후기는 아니다. 모델 카드와 라이선스, 양자화 파일을 만든 쪽의 측정표를 읽고, 받기 전에 확인할 것만 추렸다.

## 12B는 계산량이고 용량은 220B다

이 모델은 토큰마다, 층마다 전문가 512개 중 16개만 골라 쓴다(공용 전문가 하나는 늘 따라붙는다). 그래서 토큰 하나에 드는 계산은 12B 정도로 작다. 다만 다음 토큰에서 누가 뽑힐지 모르니 나머지도 어딘가에는 올려 둬야 한다. 속도를 볼 때는 12B, 메모리를 볼 때는 220B를 봐야 한다.

![Hy4.1 flash의 파라미터 구성과 토큰마다 쓰는 파라미터](/assets/posts/hy4-1-flash-local-memory/02-params.png)

전체 중 63.5B는 Engram이라는 조회용 표다. 자주 붙어 다니는 토큰 두세 개 묶음을 미리 학습해 두고 찾아 쓰는 방식이라, 메모리 대신 SSD에 놓고 읽을 수 있다. 집에서 돌려 볼 여지는 여기서 생긴다.

## 내 장비에 맞는 파일

GGUF로 변환해 올리는 곳이 여럿인데, 크기와 정확도를 함께 적어 둔 Xylolabs 파일로 계산해 봤다. Engram 35.6GB를 SSD로 빼면 이만큼 남는다.

![양자화별 파일 크기에서 Engram을 뺀 용량](/assets/posts/hy4-1-flash-local-memory/03-file-size.png)

| 장비 메모리 | 먼저 볼 파일 | 원본과의 일치율 |
|---|---|---|
| 128GB | Q4_K_M | 98.0% |
| 96GB | Q3_K_M | 97.1% |
| 64GB | IQ2_M | 93.6% |

일치율은 원본 모델과 같은 토큰을 고른 비율이고 Xylolabs가 직접 잰 값이다. 장비별 배치는 용량만 보고 내가 나눈 것이라 실제로 돌려 확인한 조합은 아니다. 64GB는 가중치만 56GB라 문맥을 조금만 늘려도 빠듯하다.

실행하려면 llama.cpp가 b13681 이상이어야 한다. 모델 카드에 있는 명령은 이렇다.

```bash
llama-server -hf Xylolabs/Hy4.1-flash-GGUF:Q4_K_M \
  -c 32768 -fitt 4096 --jinja --port 8080
```

## Q4_K_M이라고 다 같은 파일이 아니다

측정표를 보다가 눈이 간 건 이쪽이다. 이름이 똑같이 Q4_K_M인데 만든 곳에 따라 크기가 129.8GB에서 168.3GB까지 벌어진다.

![만든 곳이 다른 Q4_K_M 파일 세 개의 크기와 일치율](/assets/posts/hy4-1-flash-local-memory/04-q4-compare.png)

어느 층을 몇 비트로 줄일지 저마다 다르게 정하기 때문이다. 큰 파일이 꼭 원본에 더 가까운 것도 아니다. 물론 자기 파일을 자기가 잰 표라 그 점은 감안하고 봐야 한다.

날짜도 봐야 한다. Xylolabs는 25일과 26일에 Q4_K_M을 비롯한 여섯 개 파일을 새것으로 바꿨고, 그 전에 받았다면 다시 받으라고 적어 놨다. 공개 첫날 받아 둔 100GB짜리 파일이 벌써 옛것일 수 있다.

## API는 이름이 그대로다

텐센트 클라우드에서 `hy4-flash`를 부르던 코드는 한국 시간 24일 오후 3시부터 Hy4.1 flash가 응답한다. 모델 ID도 요금도 그대로다. 100만 토큰에 입력 0.5위안, 출력 2위안이다.

고칠 게 없어서 편하지만 나는 이런 교체가 더 신경 쓰인다. 코드는 한 줄도 안 바뀌었는데 답이 달라질 수 있어서다. 출력 형식을 파싱하는 기능이 있다면 24일 전후 결과부터 비교해 보겠다.

내려받아 쓸 때는 추론 모드가 기본으로 켜져 있다는 점도 챙겨야 한다. 짧은 분류나 요약이면 끄는 편이 빠르다.

```json
{ "chat_template_kwargs": { "reasoning_effort": "no_think" } }
```

## 라이선스와 점수

텐센트 자체 라이선스다. 모델을 API 형태로 남에게 제공하는 사업자는 연속 12개월 매출이 5천만 달러를 넘거나 월 사용자가 1억 명을 넘는 서비스에 쓰려면 따로 허가를 받아야 한다. 결과물을 밖으로 내보내지 않는 내부 사용은 이 조항에서 빠진다.

성능은 컴퓨터 조작 시험인 OSWorld 2.1에서 74.9%로, Hy4 flash보다 6.8포인트 높다고 한다. 텐센트가 발표한 수치다. 여러 앱을 오가는 작업은 더 다듬어야 한다고 스스로 적어 뒀다.

나라면 100GB부터 받지는 않는다. API로 내가 자주 시키는 일 몇 개를 넣어 보고, 답이 마음에 들면 그때 SSD 빈자리를 확인하겠다.

## 참고

- [Hy4.1 flash 모델 카드(허깅페이스)](https://huggingface.co/tencent/Hy4.1-flash)
- [Tencent-Hunyuan/Hy4.1-flash(GitHub)](https://github.com/Tencent-Hunyuan/Hy4.1-flash)
- [Tencent Hy License 1.0](https://huggingface.co/tencent/Hy4.1-flash/blob/main/LICENSE)
- [텐센트 클라우드, hy4-flash 업그레이드 공지](https://cloud.tencent.com/announce/detail/2636)
- [텐센트 클라우드, 모델 요금표](https://cloud.tencent.com/document/product/1823/130055)
- [Xylolabs GGUF 모델 카드](https://huggingface.co/Xylolabs/Hy4.1-flash-GGUF)
- [AngelSlim GGUF 모델 카드](https://huggingface.co/AngelSlim/Hy4.1-flash-GGUF)
- [GIGAZINE, Hy4.1-flash 공개 소식](https://gigazine.net/gsc_news/en/20261225-tencent-hy4-1-flash/)
