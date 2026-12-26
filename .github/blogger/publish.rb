# frozen_string_literal: true

# _blogger 폴더의 글(Markdown)을 HTML로 바꿔 Blogger에 올린다. 사용법은 README.md 참고.
# _posts의 글은 다루지 않는다.
#
#   ruby publish.rb render FILE          변환 결과만 출력한다 (네트워크 사용 안 함)
#   ruby publish.rb check                인증과 블로그 연결만 확인한다 (글은 건드리지 않음)
#   ruby publish.rb push BEFORE AFTER    두 커밋 사이에 추가되거나 바뀐 글을 올린다. 없으면 check와 같다

require "json"
require "net/http"
require "open3"
require "time"
require "uri"
require "yaml"
require "kramdown"
require "kramdown-parser-gfm"
require "rouge"

ROOT = File.expand_path("../..", __dir__)
SITE = YAML.safe_load(File.read(File.join(ROOT, "_config.yml"), encoding: "UTF-8")).fetch("url").chomp("/")

# assets/css/main.css의 코드 색과 같다. Blogger에는 그 CSS가 없어서 인라인 스타일로 넣는다.
class SiteTheme < Rouge::CSSTheme
  name "sunwoori"
  TEXT = "#1d1d1f"
  style Text, fg: TEXT
  style Comment, fg: "#8a8a85"
  style Keyword, fg: "#1f4fa3"
  style Operator::Word, fg: "#1f4fa3"
  style Str, fg: "#0b7a5a"
  style Num, fg: "#9a5b00"
  style Name::Function, fg: "#6a3fa0"
  style Name::Class, Name::Namespace, Name::Builtin, fg: "#2b6a7a"
end

class BloggerHtml < Kramdown::Converter::Html
  PRE = "margin:0 0 24px;padding:16px 18px;background:#efefec;color:#1d1d1f;border-radius:4px;" \
        "overflow-x:auto;white-space:pre;font-size:14px;line-height:1.65;" \
        "font-family:Consolas,Menlo,'D2Coding',monospace"
  CODE = "background:#efefec;color:#1d1d1f;padding:2px 5px;border-radius:3px;font-size:0.9em;" \
         "font-family:Consolas,Menlo,'D2Coding',monospace"

  def convert_codeblock(el, _indent)
    lang = (el.options[:lang] || "").split("?").first
    lexer = Rouge::Lexer.find(lang) || Rouge::Lexers::PlainText
    html = Rouge::Formatters::HTMLInline.new(SiteTheme.new).format(lexer.new.lex(el.value))
    html = html.gsub(%r{<span style="color: #{SiteTheme::TEXT}">(.*?)</span>}m, '\1')
    %(<pre style="#{PRE}"><code>#{html.chomp}</code></pre>\n)
  end

  def convert_codespan(el, _indent)
    %(<code style="#{CODE}">#{escape_html(el.value)}</code>)
  end

  def convert_img(el, indent)
    el.attr["src"] = absolute(el.attr["src"])
    el.attr["style"] = "display:block;max-width:100%;height:auto;margin:24px 0"
    super
  end

  def convert_a(el, indent)
    el.attr["href"] = absolute(el.attr["href"])
    super
  end

  def convert_table(el, indent)
    el.attr["style"] = "border-collapse:collapse;width:100%;margin:0 0 24px"
    super
  end

  def convert_td(el, indent)
    super.sub(/\A(\s*<t[dh])(?: style="([^"]*)")?/) do
      %(#{$1} style="#{[$2, 'border-bottom:1px solid #e3e3df;padding:8px 10px 8px 0'].compact.join(';')}")
    end
  end

  private

  def absolute(url)
    url.start_with?("/") && !url.start_with?("//") ? SITE + url : url
  end
end

Post = Struct.new(:name, :title, :labels, :draft, :html, keyword_init: true) do
  def self.load(path)
    name = path.delete_prefix("#{ROOT}/")[%r{\A_blogger/(\d{4}-\d{2}-\d{2}-[a-z0-9-]+)\.md\z}, 1]
    abort "#{path}: _blogger/YYYY-MM-DD-영문-이름.md 형식이 아닙니다." unless name

    text = File.read(path, encoding: "UTF-8").delete_prefix("\uFEFF").gsub("\r\n", "\n")
    parts = text.match(/\A---\n(.*?)\n---\n(.*)\z/m) or abort "#{name}: front matter가 없습니다."
    front = YAML.safe_load(parts[1], permitted_classes: [Time, Date])
    title = front["title"].to_s.strip
    abort "#{name}: title이 없습니다." if title.empty?

    new(name: name, title: title, labels: labels(front["labels"]), draft: front["draft"] == true,
        html: render(parts[2], name))
  end

  # Blogger 라벨은 쉼표를 쓸 수 없고, 한 글의 라벨을 모두 합쳐 200자까지다.
  def self.labels(list)
    all = Array(list).map { |t| t.to_s.delete(",").strip }.reject(&:empty?).uniq
    size = 0
    all.take_while { |t| (size += t.length + 1) <= 200 }
  end

  def self.render(markdown, name)
    doc = Kramdown::Document.new(markdown, input: "GFM", hard_wrap: false, syntax_highlighter: nil)
    body, warnings = BloggerHtml.convert(doc.root, doc.options)
    warnings.each { |w| warn "kramdown: #{w}" }
    <<~HTML
      <div id="src-#{name}" style="line-height:1.8;word-break:keep-all;overflow-wrap:break-word">
      #{body.strip}
      </div>
    HTML
  end

  # 이미 올린 글인지는 본문을 감싼 div의 id로 알아본다.
  def same?(item)
    item["content"].to_s.match?(/\bid=["']?src-#{Regexp.escape(name)}["'\s>]/)
  end

  # GitHub Pages에서 불러오는 이미지 주소
  def images
    html.scan(/<img[^>]*\ssrc="(#{Regexp.escape(SITE)}\/[^"]+)"/).flatten.uniq
  end
end

class Blogger
  API = "https://blogger.googleapis.com/v3"
  TOKEN = "https://oauth2.googleapis.com/token"
  class Uncertain < StandardError; end

  def blog
    @blog ||= begin
      blogs = call(:get, "/users/self/blogs")["items"] || []
      wanted = ENV["BLOGGER_BLOG_ID"].to_s.strip
      blogs = blogs.select { |b| b["id"] == wanted } unless wanted.empty?
      abort "이 구글 계정에서 쓸 수 있는 Blogger 블로그를 찾지 못했습니다." if blogs.empty?
      if blogs.size > 1
        abort "블로그가 여러 개입니다. 올릴 블로그의 ID를 BLOGGER_BLOG_ID secret에 넣어 주세요.\n" +
              blogs.map { |b| "  #{b['id']}  #{b['name']}  #{b['url']}" }.join("\n")
      end
      blogs.first
    end
  end

  def find(post)
    page = nil
    loop do
      query = [["fetchBodies", "true"], ["maxResults", "50"], ["view", "ADMIN"],
               *%w[LIVE DRAFT SCHEDULED SOFT_TRASHED].map { |s| ["status", s] },
               ["fields", "nextPageToken,items(id,url,status,content)"]]
      query << ["pageToken", page] if page
      res = call(:get, "/blogs/#{blog['id']}/posts", query: query)
      hit = (res["items"] || []).find { |i| post.same?(i) }
      return hit if hit

      page = res["nextPageToken"] or return nil
    end
  end

  # 글 하나를 한 번만 올린다. 이미 있으면 내용을 고치고, 올려 둔 초안은 draft를 지우면 공개한다.
  def upsert(post)
    body = { title: post.title, content: post.html, labels: post.labels }
    found = find(post)
    return ["새로 올림", insert(post, body)] unless found
    return ["건너뜀: Blogger 휴지통에 있는 글", found] if found["status"] == "SOFT_TRASHED"
    abort "이미 공개된 글이라 초안으로 되돌리지 않았습니다: #{found['url']}" if post.draft && found["status"] != "DRAFT"

    path = "/blogs/#{blog['id']}/posts/#{found['id']}"
    item = call(:patch, path, body: body)
    item = call(:post, "#{path}/publish") if found["status"] == "DRAFT" && !post.draft
    ["기존 글을 고침", item]
  end

  private

  # 응답을 못 받은 경우 글이 이미 만들어졌을 수 있다. 다시 보내지 않고 목록에서 확인한다.
  def insert(post, body)
    item = call(:post, "/blogs/#{blog['id']}/posts", query: [["isDraft", post.draft.to_s], ["fetchBody", "true"]], body: body)
    unless post.same?(item)
      abort "글은 올라갔지만 Blogger가 식별용 id를 지웠습니다: #{item['url']}\n" \
            "이대로 다시 실행하면 글이 두 번 올라가니, 먼저 publish.rb의 same?을 고쳐야 합니다."
    end
    item
  rescue Uncertain => e
    sleep Integer(ENV.fetch("BLOGGER_RECHECK_SECONDS", "20"))
    find(post) or abort "Blogger 응답이 불확실하고 글도 보이지 않습니다. 잠시 뒤 다시 실행하세요. (#{e.message})"
  end

  def token
    @token ||= begin
      keys = %w[BLOGGER_CLIENT_ID BLOGGER_CLIENT_SECRET BLOGGER_REFRESH_TOKEN]
      missing = keys.select { |k| ENV[k].to_s.strip.empty? }
      abort "저장소 Actions secrets에 없는 값: #{missing.join(', ')}. README의 4단계를 확인해 주세요." if missing.any?
      id, secret, refresh = keys.map { |k| ENV[k].to_s.strip }
      res = Net::HTTP.post_form(URI(TOKEN), client_id: id, client_secret: secret,
                                            refresh_token: refresh, grant_type: "refresh_token")
      data = JSON.parse(res.body)
      data["access_token"] or abort "구글 인증 실패: #{data['error']}. README의 '실패했을 때'를 확인해 주세요."
    end
  end

  def call(method, path, query: [], body: nil)
    uri = URI(API + path)
    uri.query = URI.encode_www_form(query) unless query.empty?
    req = Net::HTTP.const_get(method.capitalize).new(uri)
    req["Authorization"] = "Bearer #{token}"
    req["Content-Type"] = "application/json; charset=utf-8"
    req.body = body ? JSON.generate(body) : "" unless method == :get
    begin
      # max_retries 0: 라이브러리가 알아서 다시 보내다 글이 두 번 올라가는 일을 막는다.
      res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 20, read_timeout: 60,
                                                max_retries: 0) { |h| h.request(req) }
    rescue SystemCallError, IOError, Timeout::Error, OpenSSL::SSL::SSLError => e
      raise Uncertain, e.class.name
    end
    raise Uncertain, "HTTP #{res.code}" if res.code.to_i >= 500
    return JSON.parse(res.body) if res.is_a?(Net::HTTPSuccess)

    reason = begin
      JSON.parse(res.body).dig("error", "message")
    rescue JSON::ParserError
      nil
    end
    abort "Blogger API 오류 HTTP #{res.code}: #{reason}"
  end
end

def report(line)
  puts line
  puts "::notice title=Blogger::#{line}" if ENV["GITHUB_ACTIONS"]
  File.write(ENV["GITHUB_STEP_SUMMARY"], "- #{line}\n", mode: "a") if ENV["GITHUB_STEP_SUMMARY"]
end

# 이미지를 GitHub Pages에서 불러오므로 이미지가 먼저 열려야 한다.
def wait_for_images(post, limit: 900)
  deadline = Time.now + limit
  post.images.each do |url|
    file = File.join(ROOT, URI.decode_www_form_component(url.delete_prefix("#{SITE}/")))
    abort "저장소에 없는 이미지입니다: #{url}" unless File.file?(file)
    until Net::HTTP.get_response(URI(url)).is_a?(Net::HTTPSuccess)
      abort "이미지가 아직 열리지 않습니다: #{url} (Blogger에는 올리지 않았습니다)" if Time.now > deadline
      sleep 15
    end
  end
end

def changed_posts(before, after)
  before = "#{after}~1" if before.to_s.empty? || before.match?(/\A0+\z/)
  out, status = Open3.capture2("git", "-c", "core.quotePath=false", "diff", "--name-only", "--diff-filter=AMR",
                               before, after, "--", "_blogger/", chdir: ROOT)
  abort "git diff 실패" unless status.success?
  out.force_encoding("UTF-8").lines(chomp: true).grep(/\.md\z/)
end

def check
  blog = Blogger.new.blog
  report "연결됨: #{blog['name']} #{blog['url']}"
end

def main(args)
  mode, *rest = args
  case mode
  when "render"
    post = Post.load(File.expand_path(rest.fetch(0)))
    warn "제목: #{post.title}\n라벨: #{post.labels.join(', ')}\n초안: #{post.draft}"
    puts post.html
  when "check"
    check
  when "push"
    posts = changed_posts(*rest).map { |p| Post.load(File.join(ROOT, p)) }
    return check if posts.empty?

    blogger = Blogger.new
    posts.each do |post|
      wait_for_images(post)
      what, item = blogger.upsert(post)
      report "#{what}#{' (비공개 초안)' if post.draft}: #{post.title} #{item['url']}"
    end
  else
    abort "사용법: publish.rb render FILE | check | push BEFORE AFTER"
  end
end

main(ARGV) if $PROGRAM_NAME == __FILE__
