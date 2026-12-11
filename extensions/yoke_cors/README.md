# yoke_cors

```yerux
var options = yoke_cors.options(["https://app.example.org"])
options.prefix = String.from("/api/")
yoke_cors.init(app, move options)
```

Origins are matched exactly; `["*"]` allows all and cannot be combined with `credentials`. Preflights are
answered on routes the application has. Streamed answers carry no CORS headers.
