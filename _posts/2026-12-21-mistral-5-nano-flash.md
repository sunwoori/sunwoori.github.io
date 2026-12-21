---
title: "Mistral 5 Nano·Flash 공개, H100 한 장에 오르는 오픈 모델"
date: 2026-12-21 10:15:00 +0900
category: AI 소식
description: "Mistral이 오픈 웨이트 MoE 모델 Mistral 5 Nano와 Flash를 preview로 공개했다. 크기와 필요한 GPU, Artificial Analysis 점수, 가격과 라이선스, vLLM으로 띄우는 방법을 정리했다."
image: /assets/posts/mistral-5-nano-flash/01-cover.png
tags: [Mistral5, 오픈웨이트, MoE, LLM, vLLM, AI소식, 로컬LLM]
---

![Mistral 5 Nano·Flash 공개, H100 한 장에 오르는 오픈 모델](/assets/posts/mistral-5-nano-flash/01-cover.png)

12월 17일 Mistral이 새 모델 두 개를 오픈 웨이트로 풀었다. Mistral 5 Nano와 Mistral 5 Flash다. 둘 다 아직 preview 딱지를 달고 있고, Mistral 스스로 "패밀리의 첫 멤버"라고 부른다. 이번 preview에는 NemoChonks라는 이름이 붙었고(Hugging Face 저장소 이름도 NemoChonk로 시작한다), 사전 학습은 NVIDIA와 같이 했다. Nemotron Coalition이라는 협업 틀 안에서 처음부터 같이 학습했고, 후속 학습은 Mistral이 맡았다고 한다.

솔직히 눈길이 간 건 Flash보다 Nano 쪽이다. 전체 95B짜리 모델이 H100 한 장에 올라간다는 얘기라서.

## 두 모델의 크기

둘 다 MoE 구조다. 전문가 512개 중 토큰마다 10개를 골라 쓴다. Nano는 전체 95.2B 중 6.7B만 활성화되고, Flash는 422.1B 중 24.1B가 활성화된다. 컨텍스트는 둘 다 1M 토큰, 출력은 최대 256K 토큰까지. 입력은 텍스트와 이미지를 받는다.

![Nano와 Flash 사양 비교 표](/assets/posts/mistral-5-nano-flash/02-specs.png)

필요한 GPU 차이가 크다. Nano는 MXFP4 가중치 기준으로 H100이나 H200 한 장이면 되지만, Flash는 H100 8장, H200 4장, B200이나 B300 2장이 필요하다. 개인이나 작은 팀이 직접 띄워 볼 수 있는 건 사실상 Nano다.

## 점수는 상위권, 1위는 아님

Artificial Analysis의 Intelligence Index(추론 강도 max 기준)에서 Flash가 40, Nano가 36이 나왔다. 오픈 웨이트 모델 중 각각 3위, 5위권이다. DeepSeek V4.1 Flash가 41, Kimi K3.1 Pro가 47이니 맨 앞은 아니다.

![Artificial Analysis Intelligence Index 막대 그래프](/assets/posts/mistral-5-nano-flash/03-index.png)

그래도 Nano가 활성 파라미터 6.7B로 36을 낸 건 인상적이다. Artificial Analysis 기준 작업당 비용도 Nano가 $0.48, Flash가 $0.83으로 DeepSeek V4.1 Flash($0.86)보다 낮게 나왔다.

## 잘하는 것과 못하는 것

세부 항목을 보면 성격이 꽤 분명하다. DeepSeek V4.1 Flash와 비교했을 때 과학 문제(CritPt v2 Hard 53.5 대 42.0)나 문서 작업(GDP.pdf 27.0 대 22.8)은 앞선다. 반면 터미널에서 코딩 에이전트로 일하는 쪽은 뒤진다. Terminal-Bench 4.1은 44.4 대 53.0, Coding Agent Index는 43 대 49.

![Mistral 5 Flash와 DeepSeek V4.1 Flash 항목별 비교](/assets/posts/mistral-5-nano-flash/04-compare.png)

Mistral 발표에는 자체 모노레포 PR 200개 중 77%를 풀었다는 내부 수치도 있는데, 이건 회사 내부 측정이라 참고만 하는 게 맞을 것 같다. 코딩 에이전트로 바로 갈아탈 생각이라면 외부 벤치마크 쪽을 더 믿는 편이 안전해 보인다. 또 하나, MarkTechPost 정리로는 Flash가 코딩 작업 하나에 쓰는 토큰이 1,740만 개로 Mistral Large 4(940만 개)의 두 배 가까이 된다. 단가가 싸도 토큰을 많이 쓰면 계산이 달라진다.

## 가격과 라이선스

API 이름은 `mistral-5-flash`, `mistral-5-nano`. 100만 토큰당 Flash가 입력 $0.21, 출력 $0.60이고 Nano는 정확히 그 절반이다. 캐시 입력은 일반 입력의 약 12% 가격이라, 같은 긴 문서를 여러 번 넣는 작업이면 차이가 크게 난다.

![API 가격 표](/assets/posts/mistral-5-nano-flash/05-price.png)

라이선스는 "Mistral 5 Ecosystem Open-Weight"라는 이름의 수정된 MIT다. 상업적 사용은 되지만, 모델을 서비스로 파는 호스팅 사업자나 연 매출 10억 달러가 넘는 회사는 별도 계약이 필요하다. DeepSeek V4.1 Flash가 그냥 MIT인 것과는 다르니 회사에서 쓸 생각이면 이 부분은 먼저 읽어 보는 게 좋겠다.

## 로컬에서 띄우기

가중치는 Hugging Face에 올라와 있고, vLLM으로 띄우면 OpenAI 호환 API가 8000번 포트에 열린다. Mistral은 자체 vLLM 포크를 권장한다. 권장 샘플링 값은 temperature 1.0, top_p 1.0, min_p 0.005다.

![vLLM으로 Nano를 띄우고 OpenAI 클라이언트로 부르는 코드](/assets/posts/mistral-5-nano-flash/06-code.png)

나라면 Nano로 긴 로그나 문서 요약 같은, 토큰은 많이 먹고 실수 비용은 낮은 일부터 붙여 보겠다. 코딩 에이전트 자리를 바로 내주기에는 아직 점수가 아쉽다. preview인 만큼 정식판에서 얼마나 달라질지가 관건이다.

## 참고

- [Mistral AI, Mistral 5 발표 (2026.12.17)](https://mistral.ai/fr/news/mistral-5/)
- [Mistral 문서, Mistral 5 Nano and Flash public preview 릴리스 노트](https://docs.mistral.ai/resources/release-notes/2026-12-17-mistral-5-nano-and-flash-public-preview)
- [TechCrunch (2026.12.17)](https://techcrunch.com/2026/12/17/mistral-takes-aim-at-chinas-open-ai-dominance-with-two-new-models/)
- [MarkTechPost (2026.12.18)](https://www.marktechpost.com/2026/12/18/mistral-5-flash-nano-open-weight-moe/)
