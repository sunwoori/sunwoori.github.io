---
title: "커밋 합치기가 한 줄로, Git 2.98의 history squash"
date: 2026-12-30 08:00:00 +0900
category: 개발
description: "Git 2.98에 들어온 git history squash를 처음 보는 사람 기준으로 풀었다. 범위 쓰는 법, rebase -i와 다른 점, 다른 브랜치까지 바뀌는 기본 동작, 되돌리는 방법, 윈도우에서 지금 쓸 수 있는 명령을 표와 그림으로 정리했다."
image: /assets/posts/git-history-squash/01-cover.png
tags: [Git, githistory, squash, rebase, 커밋정리, 버전관리]
---

![커밋 합치기가 한 줄로, Git 2.98의 history squash](/assets/posts/git-history-squash/01-cover.png)

기능 하나를 만들고 커밋 기록을 보면 "로그인 화면 추가" 뒤에 "오타", "버튼 위치 다시"가 줄줄이 붙어 있을 때가 있다. 리뷰를 부탁하기 전에 하나로 합치고 싶은데, 그러려면 `git rebase -i`를 열어 `pick`을 `squash`로 고쳐야 한다. 가끔 하는 일이라 할 때마다 방법을 다시 찾게 된다.

12월 21일에 나온 Git 2.98에는 이 일을 한 줄로 끝내는 `git history squash`가 들어왔다. 커밋을 자주 쪼개 올리고 나중에 정리하는 사람, rebase가 아직 겁나는 사람에게 쓸모가 있다. 다만 다른 브랜치까지 같이 바꾸는 게 기본이라, 그것만은 알고 써야 한다.

[지난번 Git 2.98 RC 글](https://sunwoori.github.io/2026/12/20/git-3-sha256-git-2-98/)에서는 이름만 적고 넘어갔는데, 이번에는 이 명령만 처음부터 풀었다. 아래 출력은 Git 2.98.0을 소스로 빌드해 작은 예제 저장소에서 확인한 것이다.

바쁘면 이 표부터 보면 된다.

| 궁금한 것 | 짧은 답 |
|---|---|
| 무엇이 편해지나 | 편집 화면 없이 커밋 여러 개를 하나로 합친다 |
| 윈도우에서 되나 | 12월 29일 기준 squash는 아직. 나머지 네 명령은 된다 |
| 충돌이 나면 | 멈춰서 묻지 않고, 아무것도 바꾸지 않은 채 끝난다 |
| 가장 조심할 것 | 같은 커밋 위에 있는 다른 브랜치도 함께 바뀐다 |
| 바로 믿고 써도 되나 | 공식 문서에 아직 실험 기능이라고 적혀 있다 |

## 먼저 알아 둘 말

| 말 | 쉬운 뜻 |
|---|---|
| 커밋 | 어느 시점의 파일 상태를 설명과 함께 저장한 기록 |
| 해시 | 커밋마다 붙는 고유 번호. `6518a34`처럼 앞자리만 줄여 쓴다 |
| 브랜치 | 커밋 하나를 가리키는 이름표. 새로 커밋하면 이름표가 따라 움직인다 |
| HEAD | 지금 내가 서 있는 커밋 |
| squash | 여러 커밋을 하나로 합치는 일 |
| rebase | 커밋을 다른 자리에 하나씩 다시 쌓는 일 |
| reflog | 이름표가 움직인 기록. 내 컴퓨터에만 남는다 |

이 중에서 하나만 기억한다면 해시다. 커밋은 한번 만들면 고칠 수 없다. '고친다'고 부르는 일은 사실 새 커밋을 만들고 이름표를 옮겨 다는 일이고, 그래서 해시가 바뀐다. 뒤에 나오는 주의할 점은 거의 다 여기서 나온다.

## 합치기 전과 후

예제 저장소에는 커밋이 다섯 개 있다. 맨 위가 가장 최근이다.

```text
$ git log --oneline
6518a34 주문 목록 추가
145b6e8 버튼 위치 다시
38a46db 오타
173a68b 로그인 화면 추가
26ea22b 프로젝트 시작
```

가운데 세 개가 전부 로그인 화면 얘기다. 이 셋을 합친다.

```bash
git history squash --no-edit HEAD~4..HEAD~1
```

성공하면 아무 말도 나오지 않는다. 기록을 다시 보면 이렇게 되어 있다.

```text
$ git log --oneline
67b1177 주문 목록 추가
5442ff7 로그인 화면 추가
26ea22b 프로젝트 시작
```

![합치기 전 커밋 다섯 개와 합친 뒤 세 개](/assets/posts/git-history-squash/02-before-after.png)

"주문 목록 추가"도 해시가 `6518a34`에서 `67b1177`로 달라졌다. 내용은 그대로지만 바로 아래 커밋이 바뀌었으니 새로 만들어야 했다. 책 중간의 세 장을 한 장으로 줄이면 뒤쪽 쪽번호가 다 밀리는 것과 비슷하다. 앞쪽에 있는 "프로젝트 시작"은 그대로다.

명령은 이렇게 나뉜다.

| 부분 | 하는 일 |
|---|---|
| `git history` | 기록을 고치는 명령 묶음 |
| `squash` | 그중 합치기 |
| `--no-edit` | 가장 오래된 커밋의 메시지를 그대로 쓴다 |
| `HEAD~4..HEAD~1` | 합칠 범위 |

`--no-edit`를 빼면 편집기가 열리고 세 커밋의 메시지가 모두 적혀 있다. 거기서 하나로 다듬어 저장하면 된다. 작성자는 어느 쪽이든 가장 오래된 커밋의 것이 남는다.

## 범위에서 다들 한 번씩 헷갈린다

`HEAD~1`은 지금 커밋에서 한 칸 아래, `HEAD~4`는 네 칸 아래다. 범위는 `기준점..끝` 모양으로 적는데, 왼쪽 기준점은 합치는 대상에 들어가지 않는다.

![HEAD~4는 빠지고 HEAD~3부터 HEAD~1까지 합쳐진다](/assets/posts/git-history-squash/03-range.png)

합치고 싶은 가장 오래된 커밋보다 하나 더 아래를 왼쪽에 적는다고 외우면 편하다.

| 하고 싶은 일 | 범위 |
|---|---|
| 최근 2개 합치기 | `HEAD~2..HEAD` |
| 최근 3개 합치기 | `HEAD~3..HEAD` |
| 맨 위 하나는 두고 그 아래 3개 | `HEAD~4..HEAD~1` |
| 해시로 지정 | `26ea22b..145b6e8` |

최근 N개를 합칠 때는 숫자를 그대로 쓰면 된다. 세는 게 불안하면 `git log --oneline`에서 해시를 복사해 넣는 쪽이 실수가 적다.

저장소의 맨 첫 커밋은 합칠 수 없다. 그 아래에 기준점으로 삼을 커밋이 없어서다. `git history squash HEAD~4`처럼 점 두 개를 빼먹으면 이런 오류가 난다.

```text
error: not a '<base>..<tip>' revision range
```

## squash 말고 네 개가 더 있다

`git history`는 4월에 나온 Git 2.54에서 처음 등장했고, 버전이 오를 때마다 명령이 붙었다.

![Git 2.54부터 2.98까지 git history에 추가된 명령](/assets/posts/git-history-squash/04-timeline.png)

그림에서 볼 것은 내 Git 버전이 어디쯤인지다. 그 왼쪽에 있는 명령은 이미 쓸 수 있다.

| 명령 | 하는 일 | 필요한 버전 |
|---|---|---|
| `reword` | 예전 커밋의 메시지만 고친다 | 2.54 |
| `split` | 커밋 하나를 둘로 나눈다 | 2.54 |
| `fixup` | 빠뜨린 수정을 예전 커밋에 끼워 넣는다 | 2.55 |
| `drop` | 커밋 하나를 없앤다 | 2.56 |
| `squash` | 여러 커밋을 하나로 합친다 | 2.98 |

`git --version`으로 버전을 확인하면 된다. 윈도우용 Git은 12월 29일 기준 공식 내려받기 페이지에 2.56.1(2)가 올라와 있다. 11월 30일에 나온 버전이라 squash는 없지만 위의 네 개는 들어 있다.

나는 이 중에 `fixup`이 가장 자주 쓰일 것 같다. 커밋을 세 개쯤 쌓은 뒤에야 첫 커밋에 넣었어야 할 줄을 발견하는 일이 흔해서다.

```bash
git add README.md
git history fixup HEAD~4
```

첫 줄에서 고친 파일을 스테이징하고, 둘째 줄에서 네 칸 아래 커밋에 그 수정을 넣는다. 스테이징은 다음 커밋에 넣을 내용을 골라 두는 단계다. `git add`를 잊으면 `nothing to fixup: no staged changes`라고 나온다.

## rebase -i와 무엇이 다른가

같은 결과는 `git rebase -i`로도 만들 수 있다. 차이는 과정에 있다.

| 비교 | rebase -i | history |
|---|---|---|
| 방식 | 할 일 목록을 편집한다 | 할 일 하나를 명령으로 준다 |
| 충돌 | 멈추고, 풀면 이어서 간다 | 바꾸지 않고 끝낸다 |
| 다른 브랜치 | 그대로 둔다 | 함께 옮긴다 |
| 훅 | 일부가 실행된다 | 실행되지 않는다 |
| 순서 바꾸기 | 된다 | 안 된다 |

다른 브랜치 칸은 둘 다 기본 설정일 때다.

충돌은 같은 줄을 여러 커밋이 고쳐서 Git이 어느 쪽을 남길지 모르는 상황이다. rebase는 이때 작업 중간에 멈춘다. 처음 겪으면 여기가 제일 당황스럽다. `git history`는 중간 상태를 만들지 않는다. 예제에서 "오타" 커밋을 없애 보면 뒤 커밋이 같은 파일의 바로 옆줄을 건드리고 있어서 충돌이 난다.

```text
$ git history drop HEAD~2
error: failed replaying descendants
```

메시지는 불친절하지만 기록과 파일은 실행 전 그대로다. 이럴 때는 `rebase -i`로 넘어가면 된다.

훅은 커밋할 때 자동으로 도는 검사 스크립트다. 커밋 메시지 형식을 훅으로 검사하는 팀이라면, `reword`나 `squash`로 고친 메시지는 그 검사를 거치지 않는다는 점을 알아 둬야 한다.

## 백업 브랜치가 백업이 안 된다

문서에서 제일 먼저 짚어 두고 싶은 부분이다. 기록을 고치기 전에 `git branch backup`으로 브랜치를 하나 떠 두는 습관이 있을 수 있다. `git history`에서는 이 방법이 통하지 않는다. 고친 커밋 위에 있는 로컬 브랜치를 모두 새 커밋으로 옮기는 게 기본이라, 백업 브랜치도 같이 따라간다.

![다른 브랜치가 맨 위에 있을 때와 범위 중간에 있을 때](/assets/posts/git-history-squash/05-branches.png)

왼쪽처럼 뒤에 있는 브랜치는 함께 옮겨진다. 브랜치를 층층이 쌓아 작업한다면 오히려 고마운 동작이다. 오른쪽처럼 합칠 범위 중간을 가리키는 브랜치가 있으면 옮길 자리가 없어서 명령이 거절된다.

```text
error: the following branches cannot be rewritten as descendants of the squashed commit:
  mid
```

지금 브랜치만 바꾸고 싶으면 옵션을 붙인다.

```bash
git history squash --update-refs=head --no-edit HEAD~4..HEAD~1
```

`--update-refs=head`는 내가 서 있는 브랜치만 옮기라는 뜻이다. 나머지 브랜치는 옛 커밋을 계속 가리킨다.

백업이 필요하면 브랜치 대신 태그를 쓴다. 태그는 이 명령이 건드리지 않는다.

```bash
git tag before-squash
```

## 미리 보기와 되돌리기

`--dry-run`을 붙이면 브랜치를 옮기지 않고 무엇을 옮길지만 보여 준다.

```text
$ git history squash --dry-run --no-edit HEAD~4..HEAD~1
update refs/heads/main 67b11778... 6518a348...
```

실제로는 해시가 40자로 나오는데 여기서는 줄였다. 앞이 새 커밋, 뒤가 지금 커밋이다. 여기에 생각지 못한 브랜치 이름이 보이면 멈추면 된다.

이미 실행했다면 reflog에서 직전 위치를 찾는다.

```text
$ git reflog
67b1177 HEAD@{0}: squash: updating HEAD~4..HEAD~1
6518a34 HEAD@{1}: commit: 주문 목록 추가
```

`HEAD@{1}`이 합치기 전 위치다. 그리로 돌아간다.

```bash
git reset --keep "HEAD@{1}"
```

- **`--keep`:** 커밋하지 않은 수정은 살려 두고 돌아간다. 겹치는 파일이 있으면 실행을 거부한다. `--hard`는 그런 수정까지 지운다.
- **따옴표:** PowerShell은 `@{`를 자기 문법으로 읽으니 감싸는 편이 안전하다.

이 방법은 지금 브랜치만 되돌린다. 함께 옮겨진 다른 브랜치는 `git reflog show 브랜치이름`으로 따로 찾아야 한다.

## 이미 push한 커밋이라면

여기서부터는 history와 rebase가 똑같다. 원격에는 옛 커밋이, 내 쪽에는 새 커밋이 있으니 그냥 push하면 거절된다.

```text
$ git push
 ! [rejected]        main -> main (non-fast-forward)
```

Git은 이때 `git pull`부터 하라고 알려 주는데, 그 힌트를 따라 병합하면 합치기 전 커밋이 도로 섞여 들어온다. 나만 쓰는 브랜치라면 이쪽이 맞다.

```bash
git push --force-with-lease
```

내가 마지막으로 확인한 뒤 누군가 원격에 새 커밋을 올렸다면 덮어쓰지 않고 멈추는 강제 push다. `--force`는 확인 없이 덮어쓴다. 여럿이 함께 쓰는 브랜치라면 합치지 않고 두는 게 낫다.

## 안 되는 경우

| 상황 | 대신 할 것 |
|---|---|
| 고칠 커밋 뒤쪽에 병합 커밋이 있다 | `git rebase --rebase-merges` |
| 충돌이 난다 | `git rebase -i` |
| 커밋 순서를 바꾸고 싶다 | `git rebase -i` |
| 첫 커밋을 합치거나 없애고 싶다 | `git rebase -i --root` |

병합 커밋은 두 브랜치를 합칠 때 생기는 커밋이다. main을 내 브랜치에 자주 병합해 왔다면 이 제한에 먼저 걸릴 수 있다.

## 나라면 이 순서로 한다

1. `git --version`으로 쓸 수 있는 명령을 확인한다.
2. 아직 push하지 않은 브랜치에서 `reword`부터 써 본다. 메시지만 바뀌니 부담이 적다.
3. `git tag before-squash`로 태그를 하나 남긴다.
4. `--dry-run`으로 어떤 브랜치가 움직이는지 본다.
5. 실행하고 `git log --oneline`으로 확인한 뒤 태그를 지운다.

배포 스크립트에 넣는 건 미루겠다. 실험 기능이라 동작이 바뀔 수 있다고 문서 첫머리에 적혀 있다. 손으로 커밋을 정리하는 데 쓰기에는 지금도 충분해 보인다.

## 참고

- [Git 2.98.0 릴리스 노트](https://github.com/git/git/blob/v2.98.0/Documentation/RelNotes/2.98.0.adoc)
- [git-history 공식 문서(2.98.0 원문)](https://github.com/git/git/blob/v2.98.0/Documentation/git-history.adoc)
- [GitHub 블로그, Highlights from Git 2.98](https://blog.github.com/open-source/git/highlights-from-git-2-98/)
- [GitLab 블로그, What's new in Git 2.98.0](https://about.gitlab.com/blog/whats-new-in-git-2-98-0/)
- [LWN, Git 2.98.0 released](https://lwn.net/Articles/1115628/)
- [Git 윈도우용 내려받기](https://git-scm.com/install/windows)
