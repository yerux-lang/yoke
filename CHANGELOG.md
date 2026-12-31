# Changelog

## Unreleased

## 1.10.0

- Applications: `add_url_rule` and `endpoint`, `before_app_request` and `after_app_request` from a blueprint,
  `App.static_files` for a blueprint's own files and `App.before_render`.
- Requests and answers: `c.access_route`, `yoke.cache_control`, `If-Modified-Since` in `make_conditional` and
  `c.call_macro`.
- Settings: `max_cookie_size` and `debug` (the 500 of a panic says where and what).
- `run --reload` (and `cli.watch`, `cli.snapshot`): the server is built and started again when a file changes.

## 1.9.0

- Templates: `{% set name %}…{% endset %}`, `{% autoescape false %}`, `namespace()` with `{% set ns.name = … %}`,
  and the filters `format`, `center`, `wordwrap`, `urlize`, `xmlattr`, `attr`, `random` and `pprint`.
- Settings: `Config.from_json`, `get_namespace`, `open_resource`, `open_instance_resource`, `session_path`,
  `session_httponly`, `session_partitioned` and `max_form_parts` (a form with more parts now gets 413, not 400).

## 1.8.0

- `Context.set_cookie_with` and `delete_cookie_with`: path, domain, SameSite, HttpOnly, Secure and lifetime
  (`cookie_options()`).
- `Context.mimetype`, `content_length`, `referrer`, `user_agent`, `accept_languages` and `best_language`.
- `Context.make_conditional`: an `ETag` for the answer and a 304 when the visitor has it.
- `Config.from_envvar`: the settings file that an environment variable names.

## 1.7.0

- Requests: `c.args_list`, `c.form_list`, `c.value`, `c.query_string`, `c.full_path`, `c.url`, `c.base_url`,
  `c.basic_auth` and `c.bearer_token`.
- Fixed: whatever a template did not understand drew nothing or something else without any error, such as
  `{{ s.upper() }}`, `{{ (a + b) * 2 }}`, `{% set a, b = 1, 2 %}`, `for k, v in d.items()`, a loop over an object,
  `{% else if %}` or `reverse` and `join` of a text. Expressions are now read as a whole: they work or the page
  is an error. `-7 // 2` is `-4` and `%` follows the divisor, as in Jinja; `sort`, `min`, `max`, `unique` and
  `groupby` ignore case.
- Fixed: `{{ a ~ b|safe }}`, `{{ a if c else b|safe }}` and `{{ a|e|safe }}` wrote `a` without escaping it.
- Templates: methods of texts, lists and objects, `**`, parentheses, unary `-`, slices, object literals,
  unpacking in `set` and `for`, the filters `escape` and `forceescape`, `sum(attribute=)`, `join(attribute=)`.
- Changed: errors for `+` between a text and a number, arithmetic or ordering with a missing value (it used
  to count as an empty text), and filter arguments
  that were ignored before.

## 1.6.0

- Fixed: templates read a decimal literal such as `1.5` as a missing name, compared a decimal with a number as
  texts (`2.5 > 10` was true) and joined `price + 1` into `2.51`, without any error.
- Templates: decimals in comparisons and arithmetic, and `/`.
- Templates: filters `map`, `select`, `reject`, `selectattr`, `rejectattr`, `groupby`, `batch`, `slice`,
  `unique`, `list`, `items`, `dictsort`, `sort(attribute=, reverse=)`, `round`, `float`, `count`, `wordcount`,
  `filesizeformat` and `indent`; tests `eq`, `equalto`, `ne`, `gt`, `lt` and `in`.

- Fixed: templates drew something else than written, without any error: `{{ 'a' if x else 'b' }}` drew
  `true`, `a ~ b` drew its own source, and `xs[0]`, `range()` and `for x in xs if ..` drew nothing.
- Templates: `value if condition else other`, `~`, indexes `xs[0]` and `rows[n].name`, list literals,
  `range()`, `for x in xs if condition`, `loop.cycle()`, `loop.previtem` and `loop.nextitem`,
  `{% with %}`, `{% raw %}` and `{% filter %}` blocks.
- Changed: inside `[..]` an operator no longer splits the expression around it.

## 1.5.0

- `app.template_global`: templates call functions of the application, `{{ price(item.cost) }}`.
- `app.template_test`: tests of your own after `is`, `{% if n is prime %}`; they win over built-in ones.

## 1.4.0

- `Config.secret_key_fallbacks` (`YOKE_SECRET_KEY_FALLBACKS`): rotate the secret key without ending the sessions.
- `Config.proxy_hops`: the client's address behind several proxies. `c.header_all(name)`.
- `Config.session_samesite` and `Config.session_domain`.
- Fixed: with `trust_proxy`, a proxy that adds its own `X-Forwarded-For` line instead of extending the client's let
  the client choose `c.remote_addr()` and the key of `yoke_limiter.forwarded`.
- Error handlers may change the status or redirect. An answer that still has status 200 (`text`, `html`,
  `jsonify`) keeps the abort status, so existing handlers stay the same. A handler that returns
  `redirect` / `redirect_with` / `make_response` / `status` / `jsonify_status`, or `Err(redirect_instead(..))`,
  is honoured as returned.

## 1.3.0

Requires Yerux 3.11.0 or newer (`Stream.add_header` of `std.http.server`).

- Streaming routes send the security headers of the other answers however the view starts them: a plain `out.start`
  sends them too. Before, only `c.start_stream` did.
- A view adds headers of its own with `out.add_header`; `c.start_stream` keeps only the last value of a repeated header,
  so the view's `X-Frame-Options` (say) replaces the default.
- What refuses a stream no longer carries `Content-Length`; the connection closes after it.

## 1.2.1

Security release: update if you use `app.stream`.

- Security: streaming routes did not check `trusted_hosts` (a request for another host got the stream), and what
  refused a stream carried no security headers.
- Security: open streams had no limit, so with the default four workers four of them blocked the whole application.

Changes of behaviour:

- At most `Config.max_streams` (32, 1 to 256 in a settings file) streams are open at once, 503 beyond it, and `run`
  starts that many more threads when there are streaming routes. With `server_for` and your own server, keep it below
  the number of workers.
- A stream asked for a host outside `trusted_hosts` is answered 400.
- New: `c.start_stream(out, status, content_type)` starts a stream with the security headers; a plain `out.start`
  still sends none, so use it in your streaming views.

## 1.2.0

- `c.send_file(directory, name, yoke.send_options())`: a chosen media type, `inline` or `attachment`,
  `Cache-Control: max-age`, and the path rules of `send_from_directory`.
- Files (`send_file`, `send_from_directory` and `/static/`) now send `Last-Modified` and `Accept-Ranges`, answer
  `If-Modified-Since` with 304 and one `Range` with 206 or 416 (`If-Range` honoured).
- Templates: `is [not]` tests (`defined`, `none`, `even`, `odd`, `divisibleby(n)`, `string`, `number`, `mapping`,
  `sequence`, `true`, `false`), `{%- -%}` whitespace control, `extends` and `include` by variable,
  `include .. ignore missing`, `self.block()`, `loop.index0`, `loop.revindex` and `loop.length`.
  A `-` right after `{{`, `{%` or `{#` is now whitespace control: write `{{ -1 }}` with a space for a negative
  number.
- `app.register_subdomain`: blueprints for one subdomain or `<any>` label, with `cfg.server_name`.
- `trusted_hosts` entries with a leading dot admit subdomains.
- `yoke.request_context` and `testing.request_context`: a context for `url_for`, templates and the session
  outside a request.
- Test client: a `Host` given to `request_with` replaces `localhost`.

## 1.1.1

Security fix: `trusted_hosts` was not applied to static files nor to WebSocket upgrades. Upgrade if you set `trusted_hosts`.

- Fixed: `trusted_hosts` now applies to files under `/static/` and to WebSocket upgrades too; an untrusted `Host`
  gets 400. Before, both were answered whatever the `Host` said.
- Tests for static files, the 413 of `max_body`, commands of the application, CSRF, `url_value_preprocessor` and
  WebSocket views against a real server.

## 1.1.0

Production server controls, panic handling, stored sessions and more of the Flask surface. Needs Yerux 3.5.0 or
newer.

- Production server settings: `workers`, `queue`, `read_timeout_ms`, `write_timeout_ms`, `idle_timeout_ms`.
- `yoke.stop_handle()` and `yoke.run_until`: stop the server in order from the program, on every platform.
- `import yoke.shutdown` (optional, Linux and macOS): `shutdown.run` and `shutdown.run_at` stop in order on SIGTERM or
  SIGINT.
- `abort_class`, `errorhandler_for` and `blueprint_errorhandler_for`: handlers by class of error.
- `c.remote_addr()`.
- A panic in a view or a hook answers 500 through `errorhandler` and the server goes on (`std.recover`,
  experimental). On by default; `cfg.catch_panics = false` turns it off.
- `cfg.session_database`: sessions kept in a `std.sql` file, the cookie holding a signed id; `c.session_renew()`.
- Test client: `set_cookie` and `delete_cookie`.
- Default security headers on every answer (`X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`),
  kept when a view sets its own, off with `cfg.security_headers = false`.
- Templates: whole-number arithmetic, the filters `replace`, `truncate`, `urlencode`, `striptags`, `int`, `abs`,
  `string`, `sort`, `sum`, `min`, `max` and `tojson`, and `_anchor` in `url_for`.
- `c.render_string`, as `render_template_string`.
- `app.converter` (converters of your own), `app.url_defaults`, `c.session_permanent`, `app.template_filter`,
  `cfg.add_global`, `{% call %}` blocks with `caller()`, `get_flashed_messages(with_categories=, category_filter=)`
  and `yoke.secure_filename`.
- Security: the page of a 5xx error made by the framework no longer repeats its detail (it goes to the log);
  the answers to untrusted hosts and bad requests carry the security headers; `Strict-Transport-Security` when
  `secure_cookies` is on and the request came over HTTPS (through a trusted proxy).
- Test client: `head`, `options`, `post_multipart` and `testing.json_body`.
- Documentation website built from `docs/`.

### Check when updating

- Every answer now carries `X-Content-Type-Options`, `X-Frame-Options` and `Referrer-Policy` unless it set its own.
- A panic in a view or a hook now answers 500 instead of dropping the connection.

### Experimental and limits

- Experimental underneath: catching panics (`std.recover`) and `cfg.session_database` (`std.sql`, Linux, one process).
- No TLS or HTTP/2: put a proxy in front. One process.
- With Yerux 3.5.0 and 3.6.0, a connection still waiting for a worker when the server stops is closed unanswered.
- `yoke.shutdown` is for Linux and macOS; on macOS it needs Yerux 3.6.0, and it was only compiled there, never run. It is not available on Windows.

## 1.0.0

Requires Yerux 2.1.2 or newer. See [Migrating to 1.0](docs/MIGRATION.md).

- Reject malformed URL parameter declarations with a template error and match form media types exactly.
- Add seeded properties for templates, signed sessions and routes with queries.

- The public API, extensions included, is listed in `docs/API.txt`, checked by `check.sh`; stability policy in
  `docs/STABILITY.md`.
- Configuration classes (`yoke.Settings`, `from_object`), settings of your own (`set`, `c.setting`,
  `YOKE_APP_*`), `trusted_hosts`, `trust_proxy`, `c.host`, `c.scheme`, `c.external_url`.
- Command line: `run --host/--port`, `config`, `help NAME`, `cli.load_env`; `yoke.run_at`.
- `any_errorhandler` and `blueprint_any_errorhandler`.
- Guides: deploying, migrating, benchmarks (`bench/`).
- Large example `tracker`.
- Upgrade test: a session signed by 0.9.0 is read.

## 0.9.0

Needs Yerux 2.1.2 or newer.

- Extensions `yoke_caching` (values and anonymous pages with expiry, as Flask-Caching), `yoke_mail` (SMTP,
  files, console and memory, templates as HTML, as Flask-Mail) and `yoke_babel` (catalogues, plurals, language
  of the visitor, numbers and dates, as Flask-Babel).
- Tutorial `docs/tutorial/` (Flaskr, step by step, with the application factory) and the example `flaskr`;
  its code is checked in CI.
- Testing guide: `docs/testing.md`.

## 0.8.0

Needs Yerux 2.1.2 or newer (2.1.0 and 2.1.1 have HTTP server bugs).

- `app.sock(rule, endpoint, view)`: WebSocket routes, as Flask-Sock; `yoke.rooms`; `Config.max_sockets`.
- `yoke.serve_on(app, cfg, listener, stop)` and `testing.live(app, cfg, visit)` to test over a real socket.
- yoke_sql 0.2.0: `manage`, the `db` commands of Flask-Migrate (upgrade, current, history, check, migrate, dump,
  restore).
- Guides: getting started and cookbook. Examples `start`, `chat` and `cookbook`.

## 0.7.1

- Mark responses carrying session state or cookies as non-cacheable even with CSRF disabled.
- Apply the original cookie policy to deletion, validate cookie names, reject malformed redirect locations,
  and add `local_redirect` for untrusted return targets.

## 0.7.0

- Official extensions, each a package under `extensions/`: `yoke_login`, `yoke_wtf`, `yoke_cors`,
  `yoke_limiter` and `yoke_sql` (on Yurt's storage engine).
- Example `members`: the five together.

## 0.6.0

- Streaming: `app.stream` for server-sent events and long downloads, with `yoke.Stream`.
- Blueprints have their own `after_blueprint_request`, `teardown_blueprint_request`, `blueprint_errorhandler`
  and `blueprint_context_processor`; blueprint hooks run by depth, outer first before the view and last after it.
- `c.after_this_request`, `app.url_value_preprocessor`, `c.blueprint()` and `url_for(".name")`.
- Testing: `client.session_transaction` and `client.session_value`.
- `yoke.jwt`: tokens signed with HS256. Example `api`: a REST API with bearer tokens and an event stream.
- Changed: `after_request` and `teardown_request` hooks now run in the reverse of the order they were added,
  as in Flask.

## 0.5.0

- `yoke.jsonify`, `jsonify_status`, `make_response`, `redirect_with` and `abort_json`; `c.is_json` and
  `c.wants_json`.
- Fixed: an included template no longer takes the blocks of the including page, and can itself `extends`
  (it failed with "include each other without end"). Variables set inside it do not leak out.

## 0.4.0

- Class-based views: `yoke.View` with `before`, `get`, `post`, `put`, `patch` and `delete`; `app.add_view`.
- Signals: `app.connect`, `c.emit` and the request, template and flash signals.
- Logging: `c.debug`, `info`, `warn`, `error`, `app.log_sink`, `cfg.log_level`, `cfg.access_log`
  (`YOKE_LOG_LEVEL`, `YOKE_ACCESS_LOG`); 500 answers are logged.
- Templates: `macro`, `import ... as` and `from ... import`.
- Example `bookmarks` uses a view class, macros, a signal and logging.

## 0.3.0

- `app.put`, `app.patch`, `app.delete`; `OPTIONS` is answered with `204` and `Allow`.
- `<float:x>` and `<uuid:x>` converters (a value that does not convert is a 404).
- `app.context_processor`, `c.flash_as(category, message)` and `flashes` in templates.
- `c.send_from_directory(directory, name, download_name)`.
- `yoke.route_list(app)`.
- Test client: `delete`, `put_json`, `patch_json` and `request_with` extra headers.
- `app.teardown_request` and `app.csrf_exempt(endpoint_or_blueprint)`.
- `yoke.cli`: `run`, `routes`, `help` and the application's own commands.
- `cfg.from_environment(directory)`: `config.toml`, `config.<YOKE_ENV>.toml` and `YOKE_*` variables.
- Example `bookmarks`: HTML and JSON API.

## 0.2.0

- Templates: filters, `set`, `for`/`else`, `<` `<=` `>` `>=` `in` and `super()`.
- Cookies: `set_cookie`, `delete_cookie` and signed cookies bound to their name, with expiry.
- `before_blueprint_request`: a hook for the views of one blueprint.
- Test client: `follow` and `cookie`.
- Example `todo`; the Flaskr example is now `blog`.
- CI installs Yerux 2.0.0.

- Add binary attachment storage and typed `YOKE_*` overrides for TOML and environment-only configuration.

## 0.1.0

- Initial standalone package with routing and blueprints, templates, configuration, signed sessions and opt-in CSRF protection.
