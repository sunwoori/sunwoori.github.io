---
title: "구글 Gemini Transcribe 1 공개, 녹음용과 실시간용 음성 인식 정리"
date: 2026-12-12 10:00:00 +0900
category: AI 소식
description: "녹음 파일용 Transcribe 1과 스트리밍용 Live 1의 차이, 정확도 수치, 사용자 단어 목록."
image: /assets/posts/gemini-transcribe-1/01-cover.png
tags: [GeminiTranscribe, 구글AI, 음성인식, STT, AI소식, 음성에이전트]
---

![Gemini Transcribe 1과 Transcribe Live 1](/assets/posts/gemini-transcribe-1/01-cover.png)

12월 10일, 구글이 음성을 글자로 바꾸는 모델 두 개를 내놨다. 녹음된 오디오를 처리하는 Gemini Transcribe 1, 그리고 실시간 스트리밍용인 Gemini Transcribe Live 1이다. 이름에 버전 번호가 붙는 새 작명 방식을 쓴 첫 Gemini 오디오 모델이라고 하고, 기존 Gemini 3.5 Transcribe 계열을 잇는 모델이다.

요즘 AI 소식은 대부분 큰 언어 모델 이야기라 음성 인식은 조용히 지나가기 쉽다. 그런데 회의록, 자막, 상담 전화 기록처럼 실제로 손이 많이 가는 일은 거의 다 음성에서 시작한다. 그래서 이번 발표는 따로 정리해 둘 만하다고 봤다.

## 두 모델은 입력이 다르다

![Transcribe 1과 Transcribe Live 1 비교표](/assets/posts/gemini-transcribe-1/02-compare.png)

Transcribe 1은 이미 녹음된 파일을 넣는 쪽이다. 최대 8시간 길이의 오디오를 받고, 93개 언어를 지원한다. 단어마다 타임스탬프가 붙고, 15분이 안 되는 녹음이라면 화자를 최대 8명까지 나눠 준다. 구글 설명으로는 이전 Gemini 3.5 Transcribe보다 처리 속도가 30% 정도 빠르다.

Live 1은 88개 언어를 지원하고, 말이 들어오는 대로 바로 텍스트를 내보내는 용도다. 구글이 특히 강조한 건 8kHz 전화 음성이다. 잡음 섞인 짧은 대답이나 숫자·영문이 섞인 말에 강하다고 한다. 상담 센터 음성 봇이나 전화 예약 같은 서비스를 노린 모델로 보인다.

두 모델 모두 말하는 언어를 스스로 알아내 언어 태그를 함께 돌려준다.

## 어디에 쓰면 맞을까

![녹음 파일은 Transcribe 1, 스트림은 Live 1로 가는 흐름](/assets/posts/gemini-transcribe-1/03-flow.png)

고르는 기준은 단순하다. 파일이 이미 있으면 Transcribe 1, 지금 말하는 소리를 바로 받아야 하면 Live 1이다. 회의 녹음으로 회의록을 만들거나 강의 영상에 자막을 붙이는 일은 앞쪽이고, 음성 에이전트처럼 사용자가 말을 끝내기 전에 반응해야 하는 서비스는 뒤쪽이다.

음성 에이전트 프레임워크 쪽에서도 Pipecat, Agora, LiveKit, Stream이 Live 1을 붙이고 있다고 한다. 직접 스트리밍 처리를 다 짜지 않아도 되는 길이 생긴 셈이라, 음성 기능을 붙여 보고 싶던 개발자에게는 반가운 부분이다.

## 정확도 수치

![단어 오류율 막대 그래프](/assets/posts/gemini-transcribe-1/04-wer.png)

구글이 인용한 Artificial Analysis 수치로는 Transcribe 1의 녹음 오디오 단어 오류율(WER)이 2.2%다. 이전 수치는 2.6%였다. Live 1의 스트리밍 WER은 2.6%로, 이 순위에서 3위다. 다른 평가인 Voice Arena에서는 Live 1이 스트리밍 부문 WER과 고유명사 정확도 모두 1위라고 발표했다.

다만 벤치마크는 어디까지나 벤치마크다. 한국어 회의처럼 영어 용어가 섞이고 여러 사람이 말을 겹쳐 하는 환경에서 얼마나 버티는지는 직접 넣어 봐야 알 수 있다. 25개 주요 언어 중 19개가 오류율 5% 아래였다고 하는데, 그 안에 한국어가 어떤 수치인지는 발표에서 따로 짚지 않았다.

## 사용자 단어 목록이 생각보다 중요하다

![사용자 단어 목록 예시](/assets/posts/gemini-transcribe-1/05-vocab.png)

개인적으로 가장 실용적이라고 본 건 사용자 단어 목록이다. 두 모델 모두 최대 1,000개의 용어를 미리 넘겨서 인식을 보정할 수 있다. 구글은 약 이름, 종목 코드, 법률 인용을 예로 들었다.

개발 회의를 받아 적어 본 사람이라면 알 텐데, 음성 인식이 가장 자주 틀리는 게 바로 이런 용어다. EF Core, Blazor, 저장 프로시저 같은 말이 엉뚱한 한국어 단어로 바뀌어 나오면 결국 사람이 다시 고쳐야 한다. 팀에서 자주 쓰는 용어를 목록으로 관리해 두면 이런 수고가 꽤 줄어들 것 같다. 목록을 넘기는 정확한 형식은 API 문서를 확인하는 게 좋다.

## 쓸 수 있는 곳

개발자는 지금 Gemini API와 Google AI Studio에서 바로 쓸 수 있다. 기업용 Gemini에서도 정식으로 제공되고, 일반 사용자 쪽에서는 Gemini 앱과 YouTube 자동 자막(Shorts 포함)에 이미 들어갔다. Chrome에도 순차적으로 적용된다. 가격은 이번 발표 글에 나와 있지 않았다.

음성 인식은 이제 꽤 오래된 기술이지만, 긴 녹음, 화자 구분, 용어 보정이 한 모델 안에서 되는 수준까지 왔다. 회의록이나 자막 작업을 자동화할 생각이 있었다면 지금 한번 시험해 볼 만한 시점이다.

---

참고

- [Gemini Transcribe 1 발표](https://blog.google/innovation-and-ai/models-and-research/gemini-models/gemini-transcribe-1/) (Google 블로그, 2026-12-10)
{: .refs}
