# Yoke

**Documentation:** <https://yerux-lang.github.io/yoke/>

A web microframework over `std.http.server`, in the style of Flask. Install Yerux 3.11.0 or newer. New here? Read [Getting started](docs/getting-started.md), follow the [Flaskr tutorial](docs/tutorial/README.md), and keep the [Cookbook](docs/cookbook.md) and the [testing guide](docs/testing.md) at hand.

[Deploying](docs/DEPLOY.md) · [API](docs/API.txt) · [Stability](docs/STABILITY.md) ·
[Migrating to 1.0](docs/MIGRATION.md) · [Benchmarks](docs/BENCHMARKS.md) ·
[Tracker](examples/tracker/README.md), the large example. Add the pinned release to your manifest. Run `yerux lock` in your app before running it.

```toml
[dependencies]
yoke = { git = "https://github.com/yerux-lang/yoke.git", tag = "v1.10.0" }
```

```yerux
import yoke

struct Hello {}
impl yoke.Application for Hello {
  fn setup(view self, app: mut yoke.App<Hello>) { app.get("/hello/<name>", "hello", hello) }
}
fn hello(self: view Hello, c: mut yoke.Context) -> Result<yoke.Response, yoke.Abort> {
  return Ok(yoke.html("<p>Hello, {yoke.escape(c.view_arg("name"))}!</p>"))
}
fn main() { let _ = yoke.run(Hello {}, yoke.configure("a secret of 32 bytes or more, kept out"), 5000) }
```

Current version: **1.10.0** ([changes](CHANGELOG.md)).

## API reference

| Feature | Yoke |
|---|---|
| `@app.route("/x", methods=[..])` | `app.route("GET,POST", "/x", "name", view)` in `setup`, or `app.get` / `app.post` |
| `<int:id>`, `<path:p>` | the same; `c.view_int("id")`, `c.view_arg("p")` |
| `MethodView`, `as_view` | implement `yoke.View`; `app.add_view("GET,POST", "/x", "name", value)` |
| `signals`, `connect` | `app.connect(yoke.REQUEST_FINISHED, receiver)`, `c.emit(name, detail)` |
| `app.logger` | `c.info(msg)` and the like; `app.log_sink(fn)`; `cfg.log_level`, `cfg.access_log` |
| `Blueprint`, `url_prefix` | `app.register_blueprint("/auth", "auth", auth.register_routes)` |
| `request.args` / `form` / `files` / `get_json()` | `c.arg(n)` / `c.form(n)` / `c.files` / `c.json_body()?` |
| `args.getlist` / `form.getlist` / `values` | `c.args_list(n)` / `c.form_list(n)` / `c.value(n)` |
| `request.url` / `base_url` / `full_path` / `query_string` | `c.url()?` / `c.base_url()?` / `c.full_path()` / `c.query_string()` |
| `request.authorization` | `c.basic_auth()` / `c.bearer_token()` |
| `request.headers` / `cookies` | `c.header(n)` / `c.cookie(n)` |
| `session[k]` | `c.session_get` / `session_set` / `session_pop` / `session_clear` (signed cookie) |
| `response.set_cookie`, `delete_cookie` | `c.set_cookie(n, v, max_age_s)`, `c.delete_cookie(n)` |
| `set_cookie(path=…, domain=…, samesite=…, httponly=…)` | `c.set_cookie_with(n, v, options)` with `yoke.cookie_options()` |
| `request.mimetype`, `referrer`, `user_agent`, `accept_languages.best_match` | `c.mimetype()`, `c.referrer()`, `c.user_agent()`, `c.best_language(offered)` |
| `response.make_conditional` | `c.make_conditional(response)` |
| signed cookies (`itsdangerous`) | `c.set_signed_cookie(n, v, max_age_s)`, `c.signed_cookie(n)` |
| `g` | `c.set_g(n, json)` / `c.g(n)` |
| `flash`, `get_flashed_messages()` | `c.flash(msg)`, and the same call in templates |
| `redirect(url_for(..))` | `c.redirect_to("blog.index")`, `c.url_for`, `c.url_with(endpoint, name, value)` |
| `abort(404)` | `return Err(yoke.abort(404))` (`?` carries it out of helpers); `yoke.abort_json(422, value)` |
| `jsonify`, `make_response` | `yoke.jsonify(value)`, `yoke.jsonify_status(201, value)`, `yoke.make_response(body, code, type)` |
| `redirect(.., code=308)` | `yoke.redirect_with(location, 308)` |
| `request.is_json`, `accept_mimetypes` | `c.is_json()`, `c.wants_json()` |
| `@login_required` | a function that returns `Result<Int, yoke.Abort>`, called with `?` |
| `before_request`, `after_request`, `errorhandler` | methods of `app`, in `setup` |
| `Blueprint.before_request` | `app.before_blueprint_request(hook)` inside the blueprint's `register` |
| `render_template("x.html", a=..)` | `c.render("x.html", json_object)` |
| `render_template_string(src, a=..)` | `c.render_string(src, json_object)`; the text is code, never built from visitor input |
| `app.config`, `from_file` | `yoke.configure(key)`, `cfg.from_toml(file)`, `cfg.from_env()` |
| `app.test_client()` | `import yoke.testing`, `testing.client(app, cfg)`; `get`, `post_form`, `post_json`, `follow`, `cookie` |
| `put`, `patch`, `delete` | `app.put` / `app.patch` / `app.delete` |
| `context_processor` | `app.context_processor(fn)`; runs before the view |
| `flash(msg, category)` | `c.flash_as(category, msg)`; templates loop over `flashes` |
| `send_from_directory(.., as_attachment=True)` | `c.send_from_directory(dir, name, download_name)` |
| `flask routes` | `yoke.route_list(app)` |
| Flask-Sock `@sock.route` | `app.sock("/ws/<room>", "name", view)`; `yoke.rooms` to reach other connections |
| Flask-Migrate `flask db ..` | `yoke_sql.manage` in a `cli` command |
| `teardown_request` | `app.teardown_request(fn)` |
| `url_map.converters` | `app.converter("slug", accepts)`; a rule says `<slug:name>` and a value that `accepts` refuses is a 404 |
| `url_defaults` | `app.url_defaults(hook)`; the hook pushes `(name, value)` for the parameters of `endpoint` that callers leave out |
| `session.permanent = True` | `c.session_permanent(true)`; the cookie then lives `session_lifetime_s` and each request renews it |
| `@app.template_filter()` | `app.template_filter("shout", f)`, with `f(text, argument) -> String`; its answer is escaped |
| `app.jinja_env.globals` | `cfg.add_global("site", json_value)` |
| `@app.template_global()` of a function | `app.template_global("price", f)`, with `f(arguments) -> json.Value`; `{{ price(item.cost, 'EUR') }}` |
| `@app.template_test()` | `app.template_test("prime", f)`, with `f(value, arguments) -> Bool`; `{% if n is prime %}` |
| `secure_filename` | `yoke.secure_filename(name)` |
| `csrf.exempt` | `app.csrf_exempt("api")` |
| `flask run`, `flask routes`, `@app.cli.command` | `cli.dispatch(app, cfg, commands, args)` from `yoke.cli` |
| per-environment config | `cfg.from_environment(".")` |

`cfg.from_env()` returns a result and applies typed overrides for `YOKE_SECRET_KEY`, `YOKE_STATIC_FOLDER`,
`YOKE_TEMPLATE_FOLDER`, `YOKE_MAX_BODY`, `YOKE_SESSION_LIFETIME`, `YOKE_SECURE_COOKIES` and `YOKE_CSRF`.
`cfg.from_toml(file)` reads `[yoke]` and applies the same environment precedence. Maximum body size
is in bytes, session lifetime in seconds, and both must be positive.

`yoke.save_upload(part, directory, max_bytes)` writes raw multipart file bytes to a new private file
in an existing directory and returns the generated name. Choose a directory outside any static root.
`yoke.secure_filename(part.filename)` gives a name that is safe to show or to build a path from (no directories,
no leading dot, letters, digits and `._-`); `save_upload` never uses the client's name.

## Templates

`{{ a.b }}`, `{{ a['b'] }}`, `url_for('name', k=expr)`, `if`/`elif`/`else`, `for` (with `else`, `loop.index`,
`loop.index0`, `loop.revindex`, `loop.length`, `loop.first`, `loop.last`), `set`, `extends`, `block` with
`{{ super() }}` and `{{ self.name() }}`, `include` (also `ignore missing`) and comments. `extends` and `include`
take a quoted name or a variable. `{%-`, `-%}`, `{{-` and `-}}` trim the blank space on that side. Tests:
`x is [not] defined`, `none`, `even`, `odd`, `divisibleby(n)`, `string`, `number`, `mapping`, `sequence`, `true`,
`false`.
Expressions have `==`, `!=`, `<`, `<=`, `>`, `>=`, `in`, `not`, `and`, `or`. Filters can be chained:
`upper`, `lower`, `capitalize`, `title`, `trim`, `length`, `first`, `last`, `reverse`, `join(', ')`,
`default('-')` (for a missing value), `replace('a', 'b')`, `truncate(80)`, `urlencode`, `striptags`, `int`, `abs`, `string`,
`sort(attribute='age', reverse=true)`, `sum`, `min`, `max`, `map`, `select`, `reject`,
`selectattr('active')`, `rejectattr`, `groupby('team')`, `batch(3)`, `slice(3)`, `unique`, `list`, `items`,
`dictsort`, `round(2)`, `float`, `count`, `wordcount`, `filesizeformat`, `indent(4)`, `tojson` (safe inside a `<script>`: write `{{ v|tojson|safe }}`), `safe` and `e`. Every value is escaped unless the expression ends in
`|safe`. Macros take positional and named arguments with defaults, and come from the same template,
`{% import 'ui.html' as ui %}` or `{% from 'ui.html' import field %}`; they see the page data and their
parameters. A call stands alone in `{{ }}`. `{% call box('Title') %} body {% endcall %}` gives the body to the
macro `box`, which writes it with `{{ caller() }}`; the body sees the names around the `call`, not the macro's.
`get_flashed_messages(with_categories=true, category_filter=['error'])` filters the flashed messages. Blocks nest and can be
overridden one by one. An included template is a page of its own, with its own `extends` and blocks, and sees
the data, loop variables and macros of the template that includes it. `url_for('post', id=3, _anchor='comments')` ends the URL in a fragment. Arithmetic is as in
Jinja: `{{ loop.index + 1 }}`, `{{ n * 2 }}`, `/` gives a decimal, `//` and `%` round down, and `+` joins two
texts or two lists (`~` joins anything). `a if c else b`, `a ~ b`,
`xs[0]`, `rows[n].name`, `[1, 2]` and `range(1, 4)` work too; `for x in xs if x > 1`, `loop.cycle('a', 'b')`,
`loop.previtem`, `loop.nextitem`, `{% with a=1 %}`, `{% raw %}` and `{% filter upper %}`. Also `**`, `-x`,
parentheses, `not in`, slices `xs[1:]`, objects `{'a': 1}`, `{% set a, b = 1, 2 %}`, `for k, v in d.items()`, and
the methods `upper`, `lower`, `title`, `capitalize`, `strip`, `lstrip`, `rstrip`, `startswith`, `endswith`,
`replace`, `split`, `join`, `count`, `find`, `isdigit` (text), `count`, `index` (lists), `get`, `items`, `keys`
and `values` (objects).

A subset of Jinja, and what is outside it is an error of the page, never an empty or a different page: unknown
syntax, tags, filters, functions and methods, arguments a filter does not take, and arithmetic or ordering with a
missing value. A missing variable still prints nothing. `|safe` holds for the value it is written on: in
`a ~ b|safe` only `b` is left as it is. Known differences: `truncate(n)` keeps `n` characters and adds `...`
(Jinja counts the dots and does not cut words), `tojson` needs `|safe`, and `{% set %}` of a block, `namespace()`,
`autoescape` and recursive loops are errors.

## Five-minute tour

From `examples/hello`, run `yerux run` for a named route and `yerux test src` for its in-process test.
Move on to [checks](examples/checks/) for routing, config and request bodies, to [Todo](examples/todo/) for a complete
small app with persistence and to [Blog](examples/blog/)
for accounts, forms, the JSON API and uploads. [Bookmarks](examples/bookmarks/) puts an HTML site and a JSON API together.
Run `bash check.sh` from the package root for all of them.

## Deployment scope

- Every answer carries `X-Content-Type-Options: nosniff`, `X-Frame-Options: SAMEORIGIN` and `Referrer-Policy: same-origin`
  unless the view or a hook set its own; `cfg.security_headers = false` (or `YOKE_SECURITY_HEADERS=false`) turns the defaults off.
- `cfg.csrf = true` verifies `X-CSRF-Token` or the `csrf_token` form field on unsafe requests. Templates receive
  the token automatically. Signed session cookies are readable by the client. Enable `secure_cookies` behind HTTPS.
- `setup` builds a route table per request. Keep persistent request-to-request state in the application struct,
  for example in `Locked<T>`.
- Each open stream or WebSocket occupies one thread of the server.
- Production: see [workers, limits and shutdown](docs/DEPLOY.md#workers-limits-and-shutdown). Yoke does not speak
  TLS; a proxy in front does.
- The server listens on loopback. The library omits a reloader and debugger. The blog ships its own CLI and keeps
  accounts and posts in memory.

## Files

`c.send_from_directory(dir, name, download_name)` and `c.send_file(dir, name, options)` refuse `..`, hidden names
and symbolic links. Both, and `/static/`, send `ETag` and `Last-Modified`, answer 304, and serve one `Range`
(206, or 416 when it starts past the end; several ranges get the whole file). Files are read into memory, at most
16 MiB each.

```
var options = yoke.send_options()
options.as_attachment = true          // name of the file, or options.download_name
options.mimetype = String.from("text/csv; charset=utf-8")
options.max_age_s = 3600              // Cache-Control: public, max-age=3600
return c.send_file("reports", "june.csv", move options)
```

## Subdomains and request contexts

```
cfg.server_name = String.from("example.com")
cfg.trusted_hosts.push(String.from(".example.com"))       // the site and its subdomains

app.register_subdomain("admin", "", "admin", admin_routes)       // admin.example.com only
app.register_subdomain("<tenant>", "", "tenant", tenant_routes)  // c.view_arg("tenant")
```

Routes without a subdomain answer on every host; a route of the request's subdomain wins over them. `url_for`
from another host gives `//admin.example.com/..` (for `<tenant>`, pass `tenant`). The session cookie stays
per host. Streaming and WebSocket routes work in subdomains too.

`yoke.request_context(app, cfg, "GET", "/user/ada", headers)` is Flask's `app.test_request_context` and the way to
use `url_for`, `external_url` and templates from a script or a job (`testing.request_context` in tests). Request
hooks and views do not run and the session is not saved. There is no global `current_app`: a view and its helpers
receive the application and the context as parameters.

## Blueprints and hooks

```yerux
app.register_blueprint("/api", "api", |api| {
  api.register_blueprint("/v1", "v1", |v1| {
    v1.before_blueprint_request(require_token)
    v1.blueprint_errorhandler(401, as_json)
    v1.get("/tasks", "tasks", list_tasks)        // endpoint "api.v1.tasks"
  })
})
```

Before a view run the application's `before_request` hooks and then each blueprint's, from the outermost in.
After it, `c.after_this_request` changes, then the `after_blueprint_request` hooks from the innermost out and
the application's last; `teardown` hooks follow the same order. Hooks of one level run in the order added
before the view and in reverse after it. The error handler of the closest blueprint wins.

## Streaming

```yerux
fn ticks(self: view Site, c: mut yoke.Context, out: mut yoke.Stream) -> Result<Bool, yoke.Abort> {
  let _ = c.start_stream(out, 200, "text/event-stream")
  while out.open() {
    if !out.event("tick", "now") { break }
    time.sleep_ms(1000)
  }
  return Ok(true)
}

app.stream("/ticks", "ticks", ticks)
```

A stream is a GET. `trusted_hosts` and the request hooks apply to it, so the same checks protect it, but a streamed
answer carries only a status, a content type and the security headers: no cookies, no session changes, no other
headers (a hook's redirect would lose its `Location`, so abort with 401 instead). The security
headers are in place before the view runs, so `out.start` sends them; a view adds its own with `out.add_header`, and
starts with `c.start_stream` when one replaces a default. `after_request` hooks do not add headers to a stream.
Each open stream holds one worker; at most `max_streams` (32)
are open at once, one more gets 503, and `yoke.run` starts that many threads besides the ones for requests.

## Testing sessions and tokens

```yerux
client.session_transaction(|session| session.set("user", "ada"))
let page = client.get("/profile")
let who = client.session_value("user")
```

`yoke.jwt.encode(claims, key, seconds)` and `decode(token, key)` make and check HS256 tokens; see
[examples/api](examples/api/README.md).

## WebSocket

```yerux
fn talk(self: view Chat, c: mut yoke.Context, ws: mut yoke.Socket) -> Result<Bool, yoke.Abort> {
  while ws.open() {
    match ws.receive(100) {
      Text(message) => { let _ = self.rooms.send("general", message) }
      Closed(_) => { break }
      _ => {}
    }
    // send what the room has for this member: see examples/chat
  }
  return Ok(true)
}

app.sock("/ws", "talk", talk)
```

The view runs for as long as the connection; returning closes it. See the [cookbook](docs/cookbook.md#websocket)
and [examples/chat](examples/chat).

## Extensions

Each is a package in [extensions/](extensions); an application calls its `init` or helpers from `setup`.

| Package | Like | Gives |
|---|---|---|
| [yoke_login](extensions/yoke_login) | Flask-Login | `login_user`, `logout_user`, `current_user_id`, `required`, `guard`, "remember me" |
| [yoke_wtf](extensions/yoke_wtf) | Flask-WTF | declared fields and rules, validation, the form drawn again with its errors, CSRF |
| [yoke_cors](extensions/yoke_cors) | Flask-CORS | allowed origins, preflights, credentials |
| [yoke_limiter](extensions/yoke_limiter) | Flask-Limiter | requests per key and window, 429 with `Retry-After` |
| [yoke_sql](extensions/yoke_sql) | Flask-SQLAlchemy | models, migrations, transactions and queries on [Yurt](https://github.com/yerux-lang/yurt)'s engine, `get_or_404`, cursor pages |
| [yoke_caching](extensions/yoke_caching) | Flask-Caching | `get`/`set`/`remember` with expiry, `page` for anonymous visitors |
| [yoke_mail](extensions/yoke_mail) | Flask-Mail | `send`, `send_template`, SMTP relay, console, files, an outbox for tests |
| [yoke_babel](extensions/yoke_babel) | Flask-Babel | `gettext`, `ngettext`, the visitor's language, numbers and dates |

```toml
[dependencies]
yoke = { path = "../yoke" }
yoke_login = { path = "../yoke/extensions/yoke_login" }
```

Yerux takes a git dependency from the root of a repository, so for now the extensions are used from a checkout
of this one. [examples/members](examples/members) uses the first five.

## Configuration classes, hosts and the command line

```
impl yoke.Settings for Production { fn apply(view self, cfg: mut yoke.Config) { cfg.secure_cookies = true } }
cfg.from_object(Production {})
cfg.set("name", "My site")            // a view reads c.setting("name")
cfg.trusted_hosts.push("example.org") // others get 400
cfg.trust_proxy = true                // c.host(), c.scheme() and c.external_url() follow X-Forwarded-*
let _ = cli.load_env(".env")?
```

`cli.dispatch` has `run [--reload] [--host H] [--port P]`, `routes`, `config` (secrets hidden), `help` and your commands.
A trailing slash in a path is optional: `/docs` and `/docs/` are the same route. `app.any_errorhandler` takes
every error without a handler of its own, and `blueprint_any_errorhandler` does it for one blueprint.

Errors of your own classes, as `errorhandler(PaymentError)`: a view returns
`yoke.abort_class("payment", 402, "card refused")` and `app.errorhandler_for("payment", view)` (or
`blueprint_errorhandler_for`) answers it, before any handler of the status. `yoke.error_class` and
`yoke.error_message` read the error. An error handler that returns `text` / `html` / `jsonify` keeps the abort
status; one that returns another status (`make_response`, `status`, `jsonify_status`) or a redirect
(`redirect`, `redirect_with`, or `Err(redirect_instead(..))`) is served as returned.
`c.remote_addr()` is the address of the client; with `trust_proxy`, the one the proxy added to `X-Forwarded-For`
(with `cfg.proxy_hops = 2`, the one added two proxies away).

## Application factory

An application is a value, so a factory is a function that makes it from what it depends on:

```
pub fn create_app(data: yoke_sql.Db) -> Result<state.Flaskr, String> {
  let _ = data.migrate(schema.plan())?
  return Ok(state.Flaskr { data: move data })
}
```

`yoke.Config` is made apart (`from_environment`, `from_env`), so production, development and tests give the
factory different things. See the [tutorial](docs/tutorial/01-factory.md).

## Panics

A panic in a view or a hook does not take the server down: it is logged and goes to the `errorhandler` of 500 (and
to the catch-all), on a fresh context, and the teardown hooks run. It is built on `std.recover`, which is
**experimental**. What to know:

- a `Locked` or `Mutex` held by the code that panicked stays **poisoned**: later requests that use it answer 500
  until the process is restarted (an `RwLock` is not released, and they would wait);
- the session is not saved, `after_request` hooks do not run, and `defer` statements are skipped;
- if the error handler panics too, the answer is a plain 500;
- streams and WebSockets are not covered; stack overflow and out of memory still end the process;
- each request runs on a thread of its own with a copy of the request. `cfg.catch_panics = false` (or
  `YOKE_CATCH_PANICS=false`) turns the boundary off.

## Stored sessions

```
cfg.session_database = String.from("instance/sessions.db")
```

keeps the sessions in a `std.sql` file (experimental, Linux) instead of the cookie, which then holds only a signed
random id. Call `c.session_renew()` when someone signs in. The file is locked by one process at a time, two requests
of the same session write one after the other and the last wins, and expired sessions are deleted now and then.
In tests, read the session through a view: `session_transaction` and `session_value` read cookie sessions only.

## Coverage against Flask

| Area | Covered | Pending |
|---|---|---|
| Routing | verbs, `int`/`float`/`uuid`/`path` converters and converters of your own, nested blueprints, `url_value_preprocessor`, `url_defaults`, `OPTIONS`, external URLs, `_anchor`, subdomain blueprints | strict slashes (a final slash is optional), `host_matching` |
| Views | functions, view classes, error handlers (by class, status and catch-all, also per blueprint, panics included), before/after/teardown hooks, `after_this_request`, streaming and server-sent events, WebSocket routes | async views, headers of your own on streamed answers, global `current_app`, `teardown_appcontext` |
| Request and response | args, form, files, JSON, headers, cookies, downloads, `send_file` (type, disposition, `ETag`, `Last-Modified`, one `Range`), request contexts outside a request, host, trusted hosts, proxy headers, remote address | |
| Templates | inheritance, include, macros, `call` blocks, filters, functions, tests and globals of your own, arithmetic, methods of texts, lists and objects, `tojson`, `render_template_string`, `_anchor`, context processors, flashes by category, `is` tests, whitespace control, `self.block()` | `namespace`, keyword arguments to functions of your own, scoped and required blocks |
| Sessions and flashing | signed cookie session, server-side sessions in a `std.sql` file with id renewal, permanent sessions, categories and category filtering in `get_flashed_messages` | custom session interface, other session backends |
| Configuration | TOML, per-environment files, environment variables, configuration classes, settings of your own | instance folder |
| Command line | `run`, `routes`, `config`, `help`, `.env` files, custom commands | `shell`, interactive debugger (Yerux is compiled) |
| Extending | blueprints, signals, logging, extensions: login, forms, CORS, rate limits, database with `db` commands, cache, mail, translations | a registry of extensions, installing one from this repository by git |
| Testing | client with cookies and headers, `head`, `options`, multipart posts, JSON answers, session transactions | CLI runner |
| Examples | hello, checks, todo, blog, flaskr (the tutorial), bookmarks (HTML and API), api (REST with JWT), members (the extensions), start, chat (WebSocket), cookbook | JavaScript fetch, background tasks |
| Docs | this README, getting started, tutorial, testing guide, cookbook, deployment guide, API list, stability, migration, benchmarks, example READMEs | reference pages |

See the [security policy](SECURITY.md) for deployment assumptions and private reporting.
