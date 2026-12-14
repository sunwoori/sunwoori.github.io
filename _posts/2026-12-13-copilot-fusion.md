---
title: "GitHub Copilot Fusion 정식 출시, 모델 고르기를 맡기다"
date: 2026-12-13 10:15:00 +0900
category: AI 소식
description: "턴마다 모델과 처리 방식을 고르는 Copilot Fusion. Single, Cascade, Critique와 노력 수준, 요금까지 정리했다."
image: /assets/posts/copilot-fusion/01-cover.png
tags: [GitHubCopilot, CopilotFusion, AI코딩, 코딩에이전트, 개발도구, AI소식, VSCode]
---

코딩 에이전트를 쓰다 보면 은근히 손이 가는 일이 모델 고르기다. 간단한 질문에 비싼 모델을 붙이면 아깝고, 마이그레이션 같은 일에 가벼운 모델을 쓰면 결국 한 번 더 돌리게 된다.

GitHub이 12월 7일 공식 블로그에서 Copilot Fusion을 모든 Copilot 요금제에 정식 출시했다고 밝혔다. 이 고민을 대신 해 주겠다는 기능이다. 연구용 미리보기였던 Project HydraFusion이 다듬어져 나온 것이라고 한다.

![Copilot Fusion 대표 이미지](/assets/posts/copilot-fusion/01-cover.png)

## 턴마다 모델과 방식을 바꾼다

Fusion은 에이전트 작업의 턴마다 어떤 모델을 쓸지, 추론을 얼마나 깊게 할지, 어떤 순서로 처리할지를 정한다. 공식 블로그가 설명하는 처리 방식은 Single, Cascade, Critique다.

Single은 모델 하나가 끝내는 방식이고 대부분의 턴이 여기서 끝난다고 한다. Cascade는 가벼운 모델이 먼저 답을 내고 심사 모델이 1~5점으로 채점한다. 3점 이상이면 그대로 쓰고, 아니면 더 강한 모델이 고친다. Critique는 한 모델이 초안을 쓰면 다른 계열 모델들이 검토하고, 원래 모델이 그 의견을 받아 수정한다.

![세 가지 처리 방식](/assets/posts/copilot-fusion/02-modes.png)

읽으면서 괜찮다고 느낀 건 모델을 무작정 바꾸지 않는다는 점이다. 대화 중간에 모델을 자주 바꾸면 프롬프트 캐시가 깨져서 오히려 비용이 오른다. 그래서 기본은 처음 정한 모델을 유지하고 필요할 때만 다른 모델을 부른다. 블로그에 적힌 캐시 적중률은 95%다. 특정 모델에 장애가 생기면 정상인 모델로 자동으로 넘어가는 부분도 실무에서는 꽤 반갑다.

## 사용자가 고르는 건 노력 수준뿐

선택지는 Standard, High, Max다. GitHub이 권하는 기준은 아래 표와 같다.

![노력 수준별 권장 작업](/assets/posts/copilot-fusion/03-effort.png)

문서에 따르면 High와 Max는 한 작업에 여러 모델을 쓸 수 있어서 Standard보다 크레딧이 더 나간다. 나라면 평소엔 Standard로 두고, 여러 파일을 건드리는 버그 수정쯤에서 High로 올릴 것 같다. Max는 프레임워크 버전 올리기처럼 판이 큰 작업에만 아껴 쓰는 게 맞아 보인다.

## 발표된 수치

GitHub이 내세운 숫자 중에서는 비용 쪽이 눈에 띈다. Artificial Analysis Coding Agent Index v2.1에서 17개 에이전트 중 1위(60점)였고, 작업당 비용은 4.13달러로 상위 5개 중 가장 낮았다고 한다. Claude Code와 Opus 5.5(max) 조합과 비교하면 작업당 비용은 약 67% 낮고, 토큰은 절반 정도, 걸린 시간은 절반이 안 된다고 적혀 있다. Terminal-Bench 4.1 해결률은 71.2%다.

![상대 비교](/assets/posts/copilot-fusion/04-compare.png)

회사가 직접 낸 수치라 그대로 받아들이기보다는 내 저장소에서 며칠 써 보고 판단하는 편이 낫다. 벤치마크 과제와 매일 하는 화면 수정이나 쿼리 손보기는 성격이 꽤 다르다.

## 요금과 쓰는 법

Fusion 자체 요금은 따로 없다. 실제로 쓰인 모델마다 그 모델의 표준 요금이 붙는다. 12월 31일까지는 유료 요금제에서 모델 비용 30% 할인이 적용된다고 블로그에 나와 있다. 회사 계정이라면 관리자가 Fusion이 쓸 모델을 제한하거나 기본값으로 지정할 수 있다.

쓰는 법은 단순하다. Copilot 클라이언트를 최신으로 올리고, 모델 선택 목록에서 Copilot Fusion을 고른 뒤 노력 수준을 정하면 된다. 문서에는 VS Code, JetBrains IDE, Copilot CLI가 지원 대상으로 나와 있다.

## 커밋 전에 한 번 더 볼 것

문서의 제한 사항 가운데 하나는 기억해 둘 만하다. Fusion이 초안을 버리더라도, 그 초안이 작업 폴더에 만든 파일 변경은 자동으로 되돌려지지 않는다. Cascade나 Critique로 초안이 몇 번 오가면 쓰지 않은 파일이 남아 있을 수 있다. 커밋 전에 `git status`와 `git diff`를 직접 보는 습관은 그대로 가져가야 한다.

![git status 확인](/assets/posts/copilot-fusion/05-git-status.png)

모델 선택을 맡기는 건 편하지만 결과 검토까지 맡길 수는 없다. 당분간은 Standard로 써 보면서 크레딧이 하루에 얼마나 나가는지부터 볼 생각이다.

---

참고

- [Copilot Fusion 발표](https://blog.github.com/ai-and-ml/copilot-fusion-1-among-coding-agents-at-one-third-the-cost/) (GitHub 블로그, 2026-12-07)
- [Copilot Fusion](https://docs.github.com/copilot/concepts/models/copilot-fusion) (GitHub Docs)
{: .refs}
