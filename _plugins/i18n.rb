# frozen_string_literal: true

# 한국어/영어 짝 찾기.
# 한국어는 /posts/slug/, 영어는 /en/posts/slug/ 처럼 주소 앞에 /en 만 다르다.
# 모든 글과 페이지에 다음 값을 넣어 레이아웃과 head에서 쓴다.
#   page.lang_code : "ko" 또는 "en"
#   page.alt_url   : 다른 언어 판의 주소 (없으면 nil)
Jekyll::Hooks.register :site, :pre_render do |site|
  docs = site.posts.docs + site.pages
  urls = docs.map(&:url).to_h { |u| [u, true] }

  docs.each do |doc|
    code = doc.data["lang"].to_s.start_with?("en") ? "en" : "ko"
    doc.data["lang_code"] = code
    alt = code == "en" ? doc.url.delete_prefix("/en") : "/en#{doc.url}"
    doc.data["alt_url"] = urls[alt] ? alt : nil
  end
end
