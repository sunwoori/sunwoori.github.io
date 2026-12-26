# Blogger에 글 올리기

`_blogger` 폴더에 글을 넣어 `main`에 올리면 GitHub Actions가 그 글을 Blogger에 올린다. `_posts`의 글과는 따로다. `_blogger`의 글은 sunwoori.github.io에 나오지 않고, `_posts`의 글은 Blogger로 가지 않는다. Blogger 쪽이 실패해도 GitHub 블로그는 그대로다.

## 처음 한 번 할 일

1번은 폰에서도 된다. 2번부터 4번까지는 PC가 필요하다.

### 1. Blogger 블로그 만들기

[blogger.com](https://www.blogger.com)에 로그인해 블로그를 만든다. 로그인한 구글 계정을 2번과 3번에서도 그대로 쓴다.

### 2. 구글 권한 만들기 (PC)

1. [개인용 모드 설정 페이지](https://console.cloud.google.com/auth/overview/personal)를 연다.
2. 새 프로젝트를 고르고, 애플리케이션 유형은 **데스크톱 앱**으로 한다.
3. 약관을 읽고 동의한 뒤 계속을 누른다.
4. 마지막 창에서 **JSON 다운로드**를 누른다. 보안 비밀번호는 이 창에서만 볼 수 있다.
5. 같은 프로젝트의 **API 및 서비스 > 라이브러리**에서 **Blogger API**를 찾아 **사용**을 누른다.

개인용 모드는 본인 계정만 쓸 수 있는 대신 앱 심사가 없고, 테스트 상태 앱의 7일 토큰 만료도 적용되지 않는다([구글 도움말](https://support.google.com/cloud/answer/15549945)). 이미 외부용으로 만든 프로젝트는 개인용으로 바꿀 수 없어서, 유튜브 쇼츠에 쓰는 프로젝트와 따로 만든다.

### 3. 토큰 받기 (PC)

1. 이 폴더의 [get_token.py](get_token.py)를 내려받아, 2번의 JSON 파일과 같은 폴더에 둔다.
2. 그 폴더에서 PowerShell을 열고 `python get_token.py`를 실행한다.
3. 브라우저에서 같은 계정을 고르고 허용한다.

### 4. GitHub에 값 넣기 (PC)

스크립트가 값을 하나씩 복사해 준다. [저장소 Secrets](https://github.com/sunwoori/sunwoori.github.io/settings/secrets/actions)에서 **New repository secret**을 눌러 아래 이름으로 붙여 넣는다.

| 이름 | 값 |
|---|---|
| `BLOGGER_CLIENT_ID` | 클라이언트 ID |
| `BLOGGER_CLIENT_SECRET` | 클라이언트 보안 비밀번호 |
| `BLOGGER_REFRESH_TOKEN` | 갱신 토큰 |
| `BLOGGER_BLOG_ID` | 블로그가 여러 개일 때만. 올릴 블로그의 ID |

이 값들은 비밀번호와 같다. 대화창이나 저장소 파일에는 붙여 넣지 않는다.

### 5. 연결 확인

설정 파일이 `main`에 들어간 뒤, [Actions의 Blogger](https://github.com/sunwoori/sunwoori.github.io/actions/workflows/blogger.yml)에서 **Run workflow**를 누른다. 글은 올리지 않고 연결만 확인한다. 폰에서도 된다.

## 글 파일

- 글: `_blogger/YYYY-MM-DD-영문-이름.md`
- 이미지: `assets/blogger/YYYY-MM-DD-영문-이름/` 폴더. 본문에는 `/assets/blogger/...`로 적는다.

```markdown
---
title: "글 제목"
labels: [일상, 생활정보]
---

![이미지 설명](/assets/blogger/2026-12-27-example/01-cover.png)

본문
```

- `main`에 올리면 바로 **공개**된다. front matter에 `draft: true`를 넣으면 Blogger에 비공개 초안으로 올라가고, 그 줄을 지워 다시 올리면 공개된다. 이 저장소는 공개 저장소라서 글 파일 자체는 초안이어도 GitHub에서 보인다.
- 이미지는 GitHub Pages 주소로 불러온다. 이미지가 열릴 때까지 기다렸다가 글을 올린다.
- 같은 파일이 다시 돌아도 새로 만들지 않고 기존 글을 고친다. 파일 이름으로 알아보니, 올린 뒤에는 파일 이름을 바꾸지 않는다.
- 파일을 고쳐 올리면 Blogger 글도 바뀐다. Blogger에서 직접 고친 내용은 덮어쓴다.
- Blogger 휴지통에 있는 글은 다시 만들지 않는다. 여기서 파일을 지워도 Blogger 글은 남는다.

## 실패했을 때

- `invalid_grant`: 토큰이 끊겼다. 3번부터 다시 하고 `BLOGGER_REFRESH_TOKEN`을 바꾼다. 여섯 달 동안 쓰지 않거나 구글 계정에서 권한을 지우면 끊긴다.
- 그 밖의 오류: 오류 문구를 읽고, 실패한 실행에서 **Re-run jobs**를 누른다. 글이 두 번 올라가지 않는다.
