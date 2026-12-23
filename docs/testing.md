# Testing a Yoke application

Tests are `test "..." { }` blocks in `tests/`, run with `yerux test src tests`. `yoke.testing.client` sends
requests through the same parser and handler as the server, without a socket, and keeps cookies as a browser
does.

## A client per test

Build the application with a [factory](tutorial/01-factory.md), so that each test gets its own state:

```
let app = factory.create_app(yoke_sql.memory()).unwrap()
var client = testing.client(move app, factory.config(SECRET))
```

`db.test_database()` (with `yoke_sql.from`) lives in memory and hashes passwords cheaply.

## Requests and answers

| Call | Sends |
|---|---|
| `client.get(target)` | a `GET` |
| `client.post_form(target, fields)` | a form |
| `client.post_json(target, value)`, `put_json`, `patch_json` | JSON |
| `client.delete(target)`, `head`, `options` | a `DELETE`, `HEAD` or `OPTIONS` |
| `client.post_multipart(target, fields, files)` | `multipart/form-data`: text fields and files as (field, name, bytes) |
| `client.request_with(method, target, headers, content_type, body)` | anything, with extra headers |
| `client.follow(answer)` | a `GET` of the `Location` of a redirect |

An answer has `status`, `headers` and `body`; `testing.header(answer, name)` reads a header and
`testing.json_body(answer)` parses the body as JSON.

Bind an answer to a name before looking inside its body:

```
let home = client.get("/")
assert(home.body.contains("Posts"))
```

## The session and CSRF

`client.session_value(key)` reads the signed session, and `client.session_transaction` changes it, to start a
test already signed in:

```
client.session_transaction(|session| session.set("user_id", "1"))
```

With CSRF protection on, a form post needs the token: get the page with the form, then send
`client.session_value("_csrf")` as the field `csrf_token` (or the header `X-CSRF-Token`). The tutorial has a
[`submit` helper](tutorial/06-tests.md) that does it. Test that a post without it is refused with 403.

## Extensions

- `yoke_mail.memory(sender)`: read what was sent with `outbox()`.
- `yoke_caching`: give each test its own cache, or call `clear()`.
- `yoke_babel`: send `Accept-Language` with `request_with`.

## WebSockets and real sockets

`testing.live(app, cfg, visit)` serves the application on a free port of the loopback while `visit(port)` talks
to it from another thread, and returns what `visit` saw. The example [`chat`](../examples/chat) uses it.

## Without a server at all

`yoke.route_list(app)` lists the routes, and `cli.dispatch` runs a command and returns its exit code, so the
command line can be tested too.
