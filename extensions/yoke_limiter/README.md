# yoke_limiter

```yerux
struct Site { limits: yoke_limiter.Limiter }

yoke_limiter.limit(app, self.limits, "all", 100, 60, yoke_limiter.forwarded)
yoke_limiter.limit_blueprint(api, self.limits, "api", 10, 1, key_of)
let wait = self.limits.hit("login|{name}", 5, 60)       // 0: go on
if wait > 0 { return Ok(yoke_limiter.too_many(wait)) }
```

Yoke does not see the visitor's address: choose the key (`everyone`, `forwarded` behind a proxy that sets
`X-Forwarded-For`, or your own from the session or an API key). Counts live in one process and are lost when
it stops. Streams run the request hooks, so limits apply to them.
