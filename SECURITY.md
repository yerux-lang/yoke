# Security policy

## Reporting

Report suspected vulnerabilities privately using GitHub Security Advisories.
If private reporting is unavailable, contact a maintainer privately before publishing
details. Include the version, affected surface, expected security boundary, and
impact. Keep live credentials and user data out of the report.
[Report a vulnerability](https://github.com/yerux-lang/yoke/security/advisories/new)

## Threat model

Remote clients can send arbitrary HTTP input and control their browser state.
Application code, deployment configuration and the TLS proxy are trusted. The
application owns its business authorization and any access to shared storage.

- Templates escape interpolated HTML by default. Treat template source, `|safe`, and HTML passed to
  response constructors as trusted code. Use `local_redirect` for return paths supplied by clients.
- Answers carry `X-Content-Type-Options`, `X-Frame-Options` and `Referrer-Policy` by default; a view may set
  its own value, and `cfg.security_headers = false` removes the defaults. Add `Content-Security-Policy` and
  `Strict-Transport-Security` in an `after_request` hook or at the proxy, for they depend on the site.
- `c.render_string` compiles template text as code. Never build that text from request data; pass data as
  the second argument. `|tojson|safe` is the way to put data in a `<script>`; `|safe` alone is not.
- Enable CSRF for browser forms that use cookies. Exemptions are for endpoints whose authorization
  is independent of cookies. Signed sessions protect integrity, not confidentiality. Clearing or
  reissuing a signed cookie cannot revoke a previously copied value. Use a server-side session store
  for revocation requirements. The login extension rolls the CSRF token at identity changes.
- Use a unique random secret of at least 32 bytes and enable `secure_cookies` behind HTTPS.
  Session cookies use HttpOnly and SameSite=Lax. Enforce JWT issuer and audience in authorization code.
- Keep public static roots read-only to untrusted users and separate from uploaded content.
  `save_upload` is intended for a private directory and requires a size limit.
- Request parsing, headers on the wire, and socket deadlines use `std.http.server`. Set a body
  limit appropriate to the site and enforce concurrency and connection limits at the edge. Disable proxy caching for personalized streams.
- WebSocket routes refuse other origins. Request hooks run after the handshake and close the connection with
  1008 when they refuse; the session is read when it opens and not again.

## Extensions with state

- `yoke_caching.page` skips visitors with a session and answers that set a cookie. A page that depends on
  other headers or cookies (a token, the language) must not be cached with it, or must key on them.
- `yoke_mail` speaks SMTP without TLS or authentication: point it only at a relay on a trusted network.
- `yoke_babel` takes the language only from the catalogues the application loaded.
