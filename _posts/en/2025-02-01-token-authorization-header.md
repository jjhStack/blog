---
title: "[Web] Why tokens go in the Authorization header"
date: 2025-02-01 10:00:00 +01:00
description: "Where to put a token: the URL query, the request body or a header. Why URLs leak through logs and Referer, why the body doesn't fit, what the Authorization header gives you, how it differs from cookies, and the exceptions where headers can't be used"
categories: [Web]
tags: [HTTP, Authentication, Token, Security]
render_with_liquid: false
---

When calling an API, a login token is usually sent like this.

```http
GET /api/me HTTP/1.1
Host: api.example.com
Authorization: Bearer eyJhbGciOiJIUzI1NiJ9...
```

Putting the token in a header **is not required by HTTP syntax.** The request still goes through if you put it in the URL or the body. It goes in the header because the other places **leak easily or don't fit**. The standard also recommends the header.

[[https://datatracker.ietf.org/doc/html/rfc6750]]

# Where a token can go

|Place|Example|Problem|
|---|---|---|
|URL query|`/api/me?access_token=abc`|recorded in many places and passed on to others|
|request body|`{"token": "abc", ...}`|GET has no body; it mixes with the data|
|`Authorization` header|`Authorization: Bearer abc`|the standard place|
|cookie|`Cookie: session=abc`|also a header, but attached automatically (see below)|

The OAuth 2.0 Bearer token standard (RFC 6750) defines three methods (header, form body, query) and says the query method, because of its security weaknesses, **SHOULD NOT be used unless the header or body can't be**.

# Why not the URL

A URL is an "address", so many places **naturally record and share** it. If the token is in the address, every one of those records becomes a way for the token to leak.

- **Server access logs**: Nginx, Apache, load balancers and API gateways log the full request URL by default. Anyone who can read the logs sees the token.
- **Logs of devices in between**: corporate proxies, CDNs and monitoring tools record URLs too.
- **Browser history and bookmarks**: the URL in the address bar is saved as is.
- **The Referer header**: when the page loads a link or image from another site, the browser may send the previous page's address as `Referer`. The token goes to another company's server.
- **Copying and sharing**: users copy the address and paste it into a chat or an issue tracker.

HTTPS encrypts the URL only in transit. All the paths above happen at either end **after decryption**, so HTTPS can't stop them.

Headers, on the other hand, are **not logged by default** by most servers and proxies. They don't go into history, bookmarks or `Referer` either.

# Why not the body

The header and the body **don't differ in exposure risk.** With HTTPS both are encrypted the same way in transit, and server logs keep neither by default. The body is out not because of security but because of **how HTTP is built**.

- **GET doesn't carry a body.** The HTTP standard (RFC 9110) says a body in a GET request has no defined meaning and the receiver may reject the request. The browser's `fetch` throws a `TypeError` if you give a GET or HEAD request a `body`, so it doesn't even send it. Authentication is needed on GET, POST and DELETE alike, and if it lives in the body, GET has no place to put it.
- **Data and credentials are different things.** The body says "what this request is trying to do" (a transfer, a search term). The token answers "who are you". Mixing them means adding a `token` field to every API schema, and servers and gateways have to parse the body every time just to check authentication. In a header, authentication can be checked **before reading the body**.
- RFC 6750's body method is limited to `application/x-www-form-urlencoded` form requests. It doesn't fit JSON APIs.

Between the URL query and the header, though, the exposure risk really is different, because URLs end up in logs, history and `Referer` as shown above. The reason for "where to put it" changes depending on whether you're comparing against the URL or the body.

# What the Authorization header gives you

## The same place on every request

GET or POST, JSON body or file, the token is always in the `Authorization` header. The server only has to take it from **one place**. That's what lets you handle authentication once before the controller, like a Spring Security filter or an Express middleware.

The same goes for the front of the server. API gateways and proxies usually read the `Authorization` header to verify tokens, control access and rate-limit per user. If the token is in the body, you can't use that ready-made handling and have to build it yourself.

## There is a standard format

The `Authorization` header is a header the HTTP standard made specifically for authentication. Its value has the form `<scheme> <credentials>`.

|Scheme|Example|Meaning|
|---|---|---|
|`Basic`|`Basic dXNlcjpwYXNz`|`id:password` encoded in Base64 (not encryption)|
|`Bearer`|`Bearer eyJhbGci...`|anyone **holding (bearing)** the token can use it|

When authentication fails, the server answers `401 Unauthorized` with a `WWW-Authenticate` header saying which method is needed. Clients, proxies and libraries all know and follow this agreement.

## Caches don't hand your response to someone else

Under the HTTP caching standard (RFC 9111), **shared caches** like proxies and CDNs don't store the response to a request with an `Authorization` header unless the server explicitly allows it. That prevents a response with my data from being served from cache to the next person. A token in the query or a custom header doesn't get this protection.

# The header isn't encryption either

A header isn't a hidden place, just a **less recorded** one. Sent over plain HTTP, headers are visible too. Always send tokens over **HTTPS**. Whoever holds a Bearer token is its owner, so a stolen one works until it expires. That's why access tokens get short lifetimes and are renewed with a refresh token.

# Compared with cookies

Cookies are actually sent in a **header** too, called `Cookie`. The difference is **who adds it**.

|Item|`Authorization` header|Cookie|
|---|---|---|
|Who adds it|client code adds it every time|the browser adds it automatically|
|CSRF|not attached to requests sent from other sites, so safe|attached automatically, so it needs defenses (`SameSite`, CSRF tokens)|
|XSS|the token sits where JS can read it (localStorage etc.), so it can be stolen|with `HttpOnly`, JS can't read it, so it can't be stolen. Requests can still be sent from that page|
|Mostly used for|mobile apps, server-to-server calls, API calls from SPAs|web services on the same domain|

## The line is automatic attachment, not exposure

The browser attaches a cookie whenever the destination domain matches, **no matter which site started the request** (when `SameSite=None`). So an attacker, without knowing the token's value, can get a request sent from their own site to a bank API and ride on that automatic attachment. That's **CSRF** (cross-site request forgery).

With the `Authorization` header, JS has to take the token and attach it itself for authentication to work. The token sits somewhere **isolated per origin**, like localStorage or memory, so JS from another site can't read it. Another site has no way to attach it for you, so CSRF doesn't work.

Browsers treat cookies without a `SameSite` attribute differently. Chromium-based browsers treat them as `Lax` and don't attach them to POSTs started from other sites, but not every browser does that. So set `SameSite` yourself when you use cookies.

The header approach isn't free either. The token sits where JS can read it, so if your site gets an XSS hole, the token can be taken as is.

## Can JS really not read an HttpOnly cookie

It can't. When the server stores a cookie with `HttpOnly` in its response, the browser uses that cookie **only to send it with HTTP requests** and doesn't show it to JS.

```http
Set-Cookie: session=abc123; HttpOnly; Secure; SameSite=Lax; Path=/
```

```javascript
document.cookie;        // "theme=dark"  the HttpOnly session isn't in the list
document.cookie = "session=evil";   // an HttpOnly cookie can't be overwritten either
```

- It's left out of the list when reading `document.cookie`.
- Writing a cookie with the same name to overwrite it is ignored by the browser.
- The `Set-Cookie` header of a `fetch` response isn't visible to JS either; the browser hides that header from JS.
- **Only the server** can set `HttpOnly`. Cookies JS creates with `document.cookie` don't get it.

So even with XSS, an attack script is blocked from **reading the cookie's value and sending it to its own server**. But it doesn't stop XSS entirely.

|Item|An XSS script, with an `HttpOnly` cookie|
|---|---|
|Read the cookie's value|can't|
|Send the value out and use it elsewhere|can't|
|Send `fetch("/api/transfer", ...)` **from inside that page**|can. The browser attaches the cookie automatically|

In other words, `HttpOnly` only stops **token theft**. It doesn't stop requests made as the user while they have the page open. XSS itself has to be stopped with input escaping and CSP (Content Security Policy). Still, a stolen token can be used even after the user closes the page, so blocking theft alone greatly reduces the damage.

What XSS is and how to stop it is covered in this post.

[[xss]]

Neither is always better. Browser web apps often use `HttpOnly; Secure; SameSite` cookies, and app-to-server and server-to-server communication often uses the `Authorization` header.

# When headers can't be used

Some requests don't let you set headers.

- **The browser `WebSocket` API**: you can't add custom headers when connecting. Use cookies, or send a short-lived one-time ticket in the query.
- **`<img src>`, download links**: the tag sends the request, so you can't attach a header. Use a signed URL that is **valid for only a few minutes and for only one file**, like an S3 presigned URL.

When you have no choice but to put it in the URL, assume it will be logged and keep the lifetime and scope as narrow as possible.

# Code examples

```javascript
// browser fetch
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

When a browser sends an `Authorization` header to another domain, that header isn't one of CORS's "simple request" headers, so an `OPTIONS` **preflight** request goes first. The server has to allow it with `Access-Control-Allow-Headers: Authorization`.

# Summary

- Tokens go in a header not because the syntax requires it, but because it's **safer and standard** compared with the other places.
- URLs leak through server and proxy logs, browser history, `Referer`, and copying and sharing. HTTPS can't stop that.
- The header and body are encrypted the same way under HTTPS, so exposure doesn't separate them. The body is out because of HTTP's structure: GET doesn't carry a body (`fetch` throws), and mixing data with credentials means parsing the body to authenticate.
- Gateways and proxies use the `Authorization` header for authentication, access control and rate limiting.
- The `Authorization` header is in the same place on every request, its `Bearer`/`Basic` format and `401` response are standard, and shared caches don't store the response.
- A header isn't encryption either, so HTTPS is required.
- The difference from cookies is **automatic attachment**, not exposure. Cookies ride along on requests started from other sites and need CSRF defenses; with headers, JS attaches an origin-isolated token itself, which is safe against CSRF but weak against XSS.
- JS can neither read nor overwrite an `HttpOnly` cookie, so XSS can't **steal** it. But when an XSS script sends a request from that page, the cookie is attached automatically.
- Where headers can't be used, like WebSocket or image links, use short-lived signed URLs.

# Saying it out loud

> We put access tokens in the Authorization header because URLs end up in server logs, browser history, and Referer headers, and HTTPS cannot prevent leaks that happen after the request is decrypted.

> The header is also the standard place for credentials, so every request carries the token the same way, servers can check it in one filter, and shared caches will not store the response.
