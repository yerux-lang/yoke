# Cookbook

Every recipe here is part of [examples/cookbook](../examples/cookbook/src/cookbook.yx), compiled and tested by
`check.sh`. Views are registered in `setup`.

## A JSON API

```yerux
let body = c.json_body()?                                   // 400 when it is not JSON
let title = json.get_str(body, "title").unwrap_or(String.new())
if title.is_empty() { return Err(yoke.abort_with(422, "title is required")) }
return Ok(yoke.jsonify_status(201, out.value()))
```

## Error pages

```yerux
app.errorhandler(404, not_found)                            // c.wants_json() picks the format
```

A handler that returns `text`, `html` or `jsonify` keeps the abort status. Return another status with
`make_response`, `status` or `jsonify_status`, or redirect with `redirect` / `redirect_with` /
`Err(yoke.redirect_instead(..))`.

A panic (an index out of range, a division by zero) also ends in the 500 handler; `problem.detail` says what and
where, for the log, never for the client. Keep what runs inside `Locked.with` free of anything that can fail: a
panic there poisons the lock.

## Signing in

```yerux
fn signed_in(c: view yoke.Context) -> Result<String, yoke.Abort> {
  match c.session_get("user") {
    Some(name) => { return Ok(name.clone()) }
    None => { return Err(yoke.redirect_instead("/login")) }
  }
}

let name = signed_in(c)?                                    // in each private view
```

The session is a signed cookie: the visitor can read it and not change it. Clear it before signing in.
For stored passwords use [yoke_login](../extensions/yoke_login).

## Forms and CSRF

Set `cfg.csrf = true` and put `<input type="hidden" name="csrf_token" value="{{ csrf_token }}">` in every
form; scripts send the `X-CSRF-Token` header. See [examples/start](../examples/start).

## A part of the site with its own rules

```yerux
fn admin_routes(app: mut yoke.App<Kitchen>) {
  app.before_blueprint_request(admin_only)                  // Err(yoke.abort(403)) keeps a visitor out
  app.get("/health", "health", health)
}

app.register_blueprint("/admin", "admin", admin_routes)
```

## Uploads and downloads

```yerux
let name = yoke.save_upload(c.files.at(0), self.uploads, 65536)?      // a random name, mode 600
return c.send_from_directory(self.uploads, c.view_arg("name"), "file.txt")
```

Keep the directory outside the static folder. To keep the visitor's own file name, show or store it through
`yoke.secure_filename(part.filename)`: it drops directories, a leading dot and any character outside letters,
digits, `.`, `-` and `_`.

## Permanent sessions

```yerux
c.session_set("user", "ada")
c.session_permanent(true)   // the cookie lasts cfg.session_lifetime_s and is renewed by each request
```

Without it the cookie is dropped when the browser closes. `session_clear` ends either kind.

## Converters, URL defaults, filters, functions, tests and globals

```yerux
app.converter("slug", is_slug)       // fn is_slug(value: view String) -> Bool
app.get("/tag/<slug:name>", "tag", tag)
app.url_defaults(language)           // fn language(c: view yoke.Context, endpoint: view String, found: mut List<(String, String)>)

app.template_filter("shout", shout) // {{ name|shout('!') }}; fn shout(text: view String, argument: view String) -> String
cfg.add_global("site", json.Value.Str(String.from("My site")))
app.template_global("price", price)  // {{ price(item.cost) }}; fn price(arguments: view List<json.Value>) -> json.Value
app.template_test("prime", prime)    // {% if n is prime %}; fn prime(value: view json.Value, arguments: view List<json.Value>) -> Bool
```

A hook of `url_defaults` pushes the parameters that callers leave out, such as the language kept in `g`; only
those a rule names are used, and a value given to `url_for` wins. A filter's answer is escaped; add `|safe` only
for markup you made yourself.

## Macros that take a body

```
{% macro card(title) %}<section><h2>{{ title }}</h2>{{ caller() }}</section>{% endmacro %}
{% call card('News') %}<p>{{ text }}</p>{% endcall %}
```

## Server-sent events

```yerux
fn countdown(self: view Kitchen, c: mut yoke.Context, out: mut yoke.Stream) -> Result<Bool, yoke.Abort> {
  let _ = c.start_stream(out, 200, "text/event-stream")
  while out.open() { let _ = out.event("tick", "1") }
  return Ok(true)
}

app.stream("/countdown", "countdown", countdown)
```

## WebSocket

```yerux
fn echo(self: view Kitchen, c: mut yoke.Context, ws: mut yoke.Socket) -> Result<Bool, yoke.Abort> {
  while ws.open() {
    match ws.receive(1000) {
      Text(message) => { let _ = ws.send_text(message) }
      Closed(_) => { break }
      _ => {}                                               // a second went by: push what is new
    }
  }
  return Ok(true)
}

app.sock("/echo", "echo", echo)
```

- Request hooks run once the connection is open; if one refuses, it closes with code 1008.
- Other sites are refused (the `Origin` header). The session can be read and not changed.
- Each connection occupies a thread: `cfg.max_sockets` (32) at once.
- To reach other connections use `yoke.rooms`, as in [examples/chat](../examples/chat).
- Test with `testing.live(app, cfg, visit)`: the app on a loopback port while `visit` talks to it.

## Headers on every answer

```yerux
fn harden(self: view Kitchen, c: mut yoke.Context, response: mut yoke.Response) {
  yoke.header(response, "X-Content-Type-Options", "nosniff")
}

app.after_request(harden)
```

## Configuration from the environment

```yerux
var cfg = yoke.configure("")
cfg.from_env()                                              // YOKE_SECRET_KEY, YOKE_CSRF, ...
```

## A database and migrations

[yoke_sql](../extensions/yoke_sql) keeps models on Yurt's storage engine and brings `db upgrade`,
`db migrate` and the rest of Flask-Migrate's commands.
