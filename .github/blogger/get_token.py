"""Blogger 게시용 갱신 토큰을 받는다. PC에서 한 번만 실행한다. (추가 설치 없음, Python 3.8 이상)

    python get_token.py            # 같은 폴더의 client_secret*.json을 찾아 쓴다
    python get_token.py 파일.json

끝나면 GitHub Secrets에 넣을 값 세 개를 하나씩 클립보드에 복사해 준다.
이 값들은 비밀번호와 같으니 대화창이나 저장소 파일에 붙여 넣지 않는다.
"""
import base64
import hashlib
import http.server
import json
import pathlib
import secrets
import shutil
import subprocess
import sys
import urllib.error
import urllib.parse
import urllib.request
import webbrowser

SCOPE = "https://www.googleapis.com/auth/blogger"
AUTH = "https://accounts.google.com/o/oauth2/v2/auth"
TOKEN = "https://oauth2.googleapis.com/token"
BLOGS = "https://blogger.googleapis.com/v3/users/self/blogs"


def load_client():
    here = pathlib.Path(__file__).resolve().parent
    files = [pathlib.Path(a) for a in sys.argv[1:]] or sorted(here.glob("client_secret*.json"))
    if len(files) != 1:
        sys.exit("client_secret*.json 파일 하나를 이 스크립트와 같은 폴더에 두세요. "
                 f"(지금 {len(files)}개)")
    data = json.loads(files[0].read_text(encoding="utf-8"))
    if "installed" not in data:
        sys.exit("'데스크톱 앱'으로 만든 클라이언트의 JSON이 아닙니다.")
    return data["installed"]["client_id"], data["installed"]["client_secret"]


def ask_google(client_id):
    """브라우저에서 허용을 받고 (인증 코드, 검증 값, 돌아올 주소)를 돌려준다."""
    answer = {}
    state = secrets.token_urlsafe(24)
    verifier = secrets.token_urlsafe(64)
    challenge = base64.urlsafe_b64encode(hashlib.sha256(verifier.encode()).digest()).rstrip(b"=").decode()

    class Handler(http.server.BaseHTTPRequestHandler):
        def do_GET(self):
            query = dict(urllib.parse.parse_qsl(urllib.parse.urlsplit(self.path).query))
            matched = secrets.compare_digest(query.get("state", ""), state)
            if matched:
                answer.update(query)
            self.send_response(200 if matched else 404)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.end_headers()
            if matched:
                self.wfile.write("<p>끝났습니다. 이 창을 닫고 터미널로 돌아가세요.</p>".encode())

        def log_message(self, *args):
            pass  # 주소에 인증 코드가 들어 있으므로 기록하지 않는다

    with http.server.HTTPServer(("127.0.0.1", 0), Handler) as server:
        redirect = f"http://127.0.0.1:{server.server_port}"
        url = AUTH + "?" + urllib.parse.urlencode({
            "client_id": client_id, "redirect_uri": redirect, "response_type": "code", "scope": SCOPE,
            "access_type": "offline", "prompt": "consent", "state": state,
            "code_challenge": challenge, "code_challenge_method": "S256"})
        print("브라우저에서 Blogger 블로그를 만든 구글 계정을 고르고 허용해 주세요.")
        print("브라우저가 열리지 않으면 이 주소를 직접 여세요:\n" + url + "\n")
        webbrowser.open(url)
        while not answer:
            server.handle_request()
    if "code" not in answer:
        sys.exit(f"구글이 허용하지 않았습니다: {answer.get('error')}")
    return answer["code"], verifier, redirect


def fetch(request, data=None):
    try:
        with urllib.request.urlopen(request, data=data, timeout=30) as res:
            return json.load(res)
    except urllib.error.HTTPError as e:
        sys.exit(f"구글 응답 오류 {e.code}: {e.read().decode('utf-8', 'replace')}")


def hand_over(name, value):
    clip = shutil.which("clip") or shutil.which("pbcopy")
    if clip:
        subprocess.run([clip], input=value.encode("ascii"), check=True)
        input(f"[{name}] 값을 복사했습니다. GitHub에 붙여 넣고 저장한 뒤 Enter를 누르세요. ")
    else:
        print(f"{name} = {value}")


def main():
    client_id, client_secret = load_client()
    code, verifier, redirect = ask_google(client_id)
    token = fetch(TOKEN, urllib.parse.urlencode({
        "client_id": client_id, "client_secret": client_secret, "code": code,
        "code_verifier": verifier, "redirect_uri": redirect,
        "grant_type": "authorization_code"}).encode())
    if "refresh_token" not in token:
        sys.exit("갱신 토큰이 오지 않았습니다. 다시 실행해 주세요.")

    blogs = fetch(urllib.request.Request(
        BLOGS, headers={"Authorization": "Bearer " + token["access_token"]})).get("items", [])
    if not blogs:
        sys.exit("이 계정에는 Blogger 블로그가 없습니다. 블로그를 만든 계정으로 다시 실행해 주세요.")
    print("\n이 계정의 블로그:")
    for blog in blogs:
        print(f"  {blog['name']}  {blog['url']}  (ID {blog['id']})")

    print("\nGitHub 저장소 Settings > Secrets and variables > Actions에서 New repository secret을 누르고,")
    print("아래 이름으로 하나씩 만들어 주세요.\n")
    hand_over("BLOGGER_CLIENT_ID", client_id)
    hand_over("BLOGGER_CLIENT_SECRET", client_secret)
    hand_over("BLOGGER_REFRESH_TOKEN", token["refresh_token"])
    if len(blogs) > 1:
        print("블로그가 여러 개라서, 올릴 블로그의 ID를 BLOGGER_BLOG_ID라는 이름으로 하나 더 넣어 주세요.")
    print("끝났습니다. client_secret JSON 파일은 이제 지워도 됩니다.")


if __name__ == "__main__":
    main()
