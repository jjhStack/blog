---
title: "[Web] 토큰은 왜 Authorization 헤더에 넣을까"
date: 2025-02-01 10:00:00 +01:00
description: "토큰을 URL 쿼리, 요청 본문, 헤더 중 어디에 넣을지. URL이 로그와 Referer로 새는 이유, 본문이 맞지 않는 이유, Authorization 헤더의 장점, 쿠키와의 차이, 헤더를 쓸 수 없는 예외"
categories: [Web]
tags: [HTTP, 인증, 토큰, 보안]
render_with_liquid: false
---

API를 부를 때 로그인 토큰은 보통 이렇게 보낸다.

```http
GET /api/me HTTP/1.1
Host: api.example.com
Authorization: Bearer eyJhbGciOiJIUzI1NiJ9...
```

토큰을 헤더에 넣는 것이 **HTTP 문법상 강제는 아니다.** URL이나 본문에 넣어도 요청은 간다. 그래도 헤더에 넣는 이유는 다른 자리가 **새기 쉽거나 맞지 않기** 때문이다. 표준 문서도 헤더를 권장한다.

[[https://datatracker.ietf.org/doc/html/rfc6750]]

# 토큰을 넣을 수 있는 자리

|자리|예|문제|
|---|---|---|
|URL 쿼리|`/api/me?access_token=abc`|여러 곳에 기록되고 남에게 전달된다|
|요청 본문|`{"token": "abc", ...}`|GET에는 본문이 없다. 데이터와 섞인다|
|`Authorization` 헤더|`Authorization: Bearer abc`|표준 자리|
|쿠키|`Cookie: session=abc`|같은 헤더지만 자동으로 실려 간다(아래 참고)|

OAuth 2.0 Bearer 토큰 표준(RFC 6750)은 세 방법(헤더, 폼 본문, 쿼리)을 정의하면서, 쿼리 방식은 보안 약점 때문에 **헤더나 본문으로 보낼 수 없을 때가 아니면 쓰지 말라(SHOULD NOT)**고 적어 두었다.

# URL에 넣으면 안 되는 이유

URL은 "주소"라서 여러 곳이 **당연히 기록하고 공유하는** 값이다. 토큰이 주소에 들어 있으면 그 기록이 모두 토큰 유출 경로가 된다.

- **서버 접근 로그**: Nginx, Apache, 로드밸런서, API 게이트웨이는 기본 설정으로 요청 URL 전체를 로그에 남긴다. 로그를 볼 수 있는 사람은 토큰도 본다.
- **중간 장비 로그**: 회사 프록시, CDN, 모니터링 도구도 URL을 기록한다.
- **브라우저 방문 기록과 북마크**: 주소창에 찍힌 URL이 그대로 저장된다.
- **Referer 헤더**: 그 페이지에서 다른 사이트의 링크나 이미지를 불러오면, 브라우저가 이전 페이지 주소를 `Referer`로 보낼 수 있다. 토큰이 다른 회사 서버로 넘어간다.
- **복사와 공유**: 사용자가 주소를 복사해 메신저나 이슈 트래커에 붙여 넣는다.

HTTPS는 전송 중에만 URL을 암호화한다. 위 경로는 모두 **암호화가 끝난 뒤** 양쪽 끝에서 일어나므로 HTTPS로 막을 수 없다.

반면 헤더는 대부분의 서버와 프록시가 **기본적으로 로그에 남기지 않는다.** 방문 기록, 북마크, `Referer`에도 들어가지 않는다.

# 본문에 넣지 않는 이유

헤더와 본문은 **노출 위험으로는 구분되지 않는다.** HTTPS를 쓰면 전송 구간에서 헤더와 본문이 똑같이 암호화되고, 서버 로그도 기본 설정으로는 둘 다 남기지 않는다. 본문이 안 되는 이유는 보안이 아니라 **HTTP 구조**에서 나온다.

- **GET에는 본문을 싣지 않는다.** HTTP 표준(RFC 9110)은 GET 요청의 본문에 정해진 의미가 없고, 받는 쪽이 요청을 거부할 수도 있다고 적어 두었다. 브라우저 `fetch`는 GET, HEAD 요청에 `body`를 주면 `TypeError`를 던져서 보내지도 않는다. 인증은 GET, POST, DELETE 모든 요청에 필요한데, 본문에 두면 GET에서는 실을 자리부터 없다.
- **데이터와 인증 정보는 성격이 다르다.** 본문은 "이 요청으로 무엇을 하려는가"(송금 내용, 검색어)를 담는다. 토큰은 "너는 누구냐"에 답한다. 둘을 섞으면 모든 API 스키마에 `token` 필드를 끼워 넣어야 하고, 서버와 게이트웨이는 인증 하나 확인하려고 매번 본문을 파싱해야 한다. 헤더에 두면 **본문을 읽기 전에** 인증부터 거를 수 있다.
- RFC 6750의 본문 방식은 `application/x-www-form-urlencoded` 폼 요청에서만 쓰도록 제한되어 있다. JSON API에는 맞지 않는다.

반면 URL 쿼리와 헤더 사이에서는 노출 위험이 실제로 다르다. URL은 위에서 본 것처럼 로그, 방문 기록, `Referer`에 남기 때문이다. "어디에 넣을까"는 비교 대상이 URL인지 본문인지에 따라 이유가 달라진다.

# Authorization 헤더의 장점

## 모든 요청에서 같은 자리

GET이든 POST든, 본문이 JSON이든 파일이든 토큰은 항상 `Authorization` 헤더에 있다. 서버는 **한 곳**에서만 꺼내면 된다. Spring Security의 필터, Express의 미들웨어처럼 컨트롤러에 들어가기 전에 인증을 한 번에 처리할 수 있는 것도 이 덕분이다.

서버 앞단도 마찬가지다. API 게이트웨이와 프록시는 보통 `Authorization` 헤더를 읽어서 토큰 검증, 접근 제어, 사용자별 레이트 리밋을 처리한다. 토큰을 본문에 두면 이미 갖춰진 인증 처리를 쓰지 못하고 직접 만들어야 한다.

## 표준 형식이 정해져 있다

`Authorization` 헤더는 HTTP 표준이 인증을 위해 따로 만든 헤더다. 값은 `<스킴> <자격 증명>` 형식이다.

|스킴|예|뜻|
|---|---|---|
|`Basic`|`Basic dXNlcjpwYXNz`|`아이디:비밀번호`를 Base64로 인코딩 (암호화 아님)|
|`Bearer`|`Bearer eyJhbGci...`|토큰을 **가진 사람(bearer)**이면 누구든 쓸 수 있다|

인증에 실패하면 서버는 `401 Unauthorized`와 `WWW-Authenticate` 헤더로 어떤 방식이 필요한지 알려 준다. 클라이언트, 프록시, 라이브러리가 모두 이 약속을 알고 동작한다.

## 캐시가 남의 응답을 돌려주지 않는다

HTTP 캐시 표준(RFC 9111)에 따라 프록시나 CDN 같은 **공유 캐시**는 `Authorization` 헤더가 있는 요청의 응답을, 서버가 명시적으로 허용하지 않는 한 저장하지 않는다. 내 정보가 담긴 응답이 다음 사람에게 캐시로 전달되는 사고를 막는다. 토큰을 쿼리나 커스텀 헤더에 넣으면 이 보호를 받지 못한다.

# 헤더도 암호화는 아니다

헤더는 숨겨진 자리가 아니라 **덜 기록되는** 자리다. HTTP(평문)로 보내면 헤더도 그대로 보인다. 토큰은 반드시 **HTTPS**로 보낸다. Bearer 토큰은 가진 사람이 곧 주인이므로, 탈취되면 만료될 때까지 그대로 쓰인다. 그래서 만료 시간을 짧게 두고 refresh 토큰으로 다시 받는다.

# 쿠키와 비교

쿠키도 사실 `Cookie`라는 **헤더**로 전송된다. 차이는 **누가 넣느냐**다.

|구분|`Authorization` 헤더|쿠키|
|---|---|---|
|넣는 주체|클라이언트 코드가 매번 직접 넣는다|브라우저가 자동으로 넣는다|
|CSRF|다른 사이트가 보낸 요청에는 실리지 않아 안전하다|자동으로 실려서 대비가 필요하다 (`SameSite`, CSRF 토큰)|
|XSS|토큰을 JS가 읽을 수 있는 곳(localStorage 등)에 두므로 훔쳐 갈 수 있다|`HttpOnly`로 두면 JS가 읽을 수 없어 훔쳐 가지는 못한다. 그래도 그 페이지에서 요청은 보낼 수 있다|
|주로 쓰는 곳|모바일 앱, 서버 간 호출, SPA의 API 호출|같은 도메인의 웹 서비스|

## 기준은 노출이 아니라 자동 첨부다

쿠키는 요청이 **어느 사이트에서 시작됐든** 목적지 도메인만 맞으면 브라우저가 자동으로 붙인다(`SameSite=None`일 때). 그래서 공격자는 토큰 값을 몰라도, 자기 사이트에서 은행 API로 요청을 보내게 만들어 이 자동 첨부에 올라탈 수 있다. 이것이 **CSRF**(사이트 간 요청 위조)다.

`Authorization` 헤더 방식에서는 JS가 토큰을 꺼내 직접 붙여야 인증이 된다. 토큰은 localStorage나 메모리처럼 **오리진별로 격리된 곳**에 있어서 다른 사이트의 JS는 값을 읽을 수 없다. 남의 사이트가 대신 붙여 줄 방법이 없으니 CSRF가 성립하지 않는다.

`SameSite` 속성을 지정하지 않은 쿠키는 브라우저마다 다르게 다룬다. Chrome 계열은 `Lax`로 간주해서 다른 사이트에서 시작된 POST에는 싣지 않지만, 모든 브라우저가 그런 것은 아니다. 그래서 쿠키를 쓸 때는 `SameSite`를 직접 지정한다.

헤더 방식도 공짜는 아니다. JS가 읽을 수 있는 곳에 토큰을 두므로, 내 사이트에 XSS가 생기면 토큰을 그대로 가져갈 수 있다.

## HttpOnly 쿠키는 JS가 정말 못 읽을까

못 읽는다. 서버가 응답에 `HttpOnly`를 붙여 쿠키를 저장시키면, 브라우저는 그 쿠키를 **HTTP 요청에 실어 보낼 때만** 쓰고 JS에는 보여 주지 않는다.

```http
Set-Cookie: session=abc123; HttpOnly; Secure; SameSite=Lax; Path=/
```

```javascript
document.cookie;        // "theme=dark"  HttpOnly인 session은 목록에 없다
document.cookie = "session=evil";   // HttpOnly 쿠키는 덮어쓸 수도 없다
```

- `document.cookie`로 읽을 때 목록에서 빠진다.
- 같은 이름으로 써서 덮어쓰려고 해도 브라우저가 무시한다.
- `fetch` 응답의 `Set-Cookie` 헤더도 JS에 보이지 않는다. 브라우저가 JS에 숨기는 헤더다.
- `HttpOnly`는 **서버만** 붙일 수 있다. JS가 `document.cookie`로 만든 쿠키에는 붙지 않는다.

그래서 XSS가 생겨도 공격 스크립트가 쿠키 **값을 꺼내 자기 서버로 보내는 것**은 막힌다. 하지만 XSS를 완전히 막지는 못한다.

|구분|`HttpOnly` 쿠키에서 XSS 스크립트가|
|---|---|
|쿠키 값 읽기|못 한다|
|쿠키 값을 밖으로 보내서 다른 곳에서 쓰기|못 한다|
|**그 페이지 안에서** `fetch("/api/transfer", ...)` 보내기|할 수 있다. 브라우저가 쿠키를 자동으로 싣는다|

즉 `HttpOnly`는 **토큰 탈취**를 막을 뿐, 사용자가 페이지를 열어 둔 동안 그 사용자인 척 요청하는 것까지 막지는 못한다. XSS 자체는 입력 이스케이프와 CSP(Content Security Policy)로 막아야 한다. 그래도 탈취된 토큰은 사용자가 페이지를 닫은 뒤에도 쓸 수 있으므로, 탈취를 막는 것만으로도 피해가 크게 줄어든다.

XSS가 무엇이고 어떻게 막는지는 아래 글에 정리했다.

[[xss]]

어느 쪽이 무조건 낫지 않다. 브라우저 웹 앱은 `HttpOnly; Secure; SameSite` 쿠키를, 앱과 서버 간 통신은 `Authorization` 헤더를 많이 쓴다.

# 헤더를 쓸 수 없는 경우

헤더를 직접 정할 수 없는 요청도 있다.

- **브라우저의 `WebSocket` API**: 연결할 때 커스텀 헤더를 넣을 수 없다. 쿠키를 쓰거나, 짧게 유효한 일회용 티켓을 쿼리로 보내는 방법을 쓴다.
- **`<img src>`, 다운로드 링크**: 태그가 요청을 보내므로 헤더를 붙일 수 없다. S3의 presigned URL처럼 **몇 분만 유효하고 한 파일에만 쓸 수 있는** 서명 URL을 쓴다.

어쩔 수 없이 URL에 넣을 때는 로그에 남는다고 가정하고, 유효 시간과 권한 범위를 최대한 좁힌다.

# 코드 예

```javascript
// 브라우저 fetch
fetch("https://api.example.com/api/me", {
  headers: { Authorization: `Bearer ${token}` },
});
```

```java
// Java 11+ HttpClient
HttpRequest req = HttpRequest.newBuilder(URI.create("https://api.example.com/api/me"))
        .header("Authorization", "Bearer " + token)
        .GET()
        .build();
```

브라우저에서 다른 도메인으로 `Authorization` 헤더를 보내면, 이 헤더는 CORS의 "단순 요청" 헤더가 아니라서 실제 요청 전에 `OPTIONS` **preflight** 요청이 먼저 간다. 서버는 `Access-Control-Allow-Headers: Authorization`으로 허용해야 한다.

# 정리

- 토큰을 헤더에 넣는 것은 문법상 강제가 아니라, 다른 자리보다 **안전하고 표준이기** 때문이다.
- URL은 서버·프록시 로그, 방문 기록, `Referer`, 복사·공유로 새어 나간다. HTTPS로도 막을 수 없다.
- 헤더와 본문은 HTTPS에서 똑같이 암호화되므로 노출로는 구분되지 않는다. 본문이 안 되는 이유는 HTTP 구조다. GET에는 본문을 싣지 않고(`fetch`는 오류), 데이터와 인증 정보를 섞으면 인증하려고 본문을 파싱해야 한다.
- 게이트웨이와 프록시는 `Authorization` 헤더로 인증, 접근 제어, 레이트 리밋을 처리한다.
- `Authorization` 헤더는 모든 요청에서 같은 자리이고, `Bearer`/`Basic` 형식과 `401` 응답이 표준이며, 공유 캐시가 응답을 저장하지 않는다.
- 헤더도 암호화가 아니므로 HTTPS가 필수다.
- 쿠키와의 차이는 노출이 아니라 **자동 첨부**다. 쿠키는 다른 사이트에서 시작된 요청에도 실려 CSRF 대비가 필요하고, 헤더는 오리진별로 격리된 토큰을 JS가 직접 붙이므로 CSRF에는 안전하지만 XSS에 약하다.
- `HttpOnly` 쿠키는 JS가 읽지도 덮어쓰지도 못해 XSS로 **탈취**되지 않는다. 다만 XSS 스크립트가 그 페이지에서 요청을 보내면 쿠키는 자동으로 실린다.
- WebSocket, 이미지 링크처럼 헤더를 못 쓰는 곳은 짧게 유효한 서명 URL을 쓴다.

# 영어로 설명하기

> We put access tokens in the Authorization header because URLs end up in server logs, browser history, and Referer headers, and HTTPS cannot prevent leaks that happen after the request is decrypted.

> The header is also the standard place for credentials, so every request carries the token the same way, servers can check it in one filter, and shared caches will not store the response.
