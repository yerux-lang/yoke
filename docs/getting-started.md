# Getting started

A guest book in a few minutes. The finished program is [examples/start](../examples/start), tested by `check.sh`.

## 1. A project

Install Yerux 3.11.0 or newer, clone Yoke beside your program, and create the project:

```sh
git clone https://github.com/yerux-lang/yoke.git
yerux new guestbook && cd guestbook
```

Add Yoke to `yerux.toml` and lock it:

```toml
[dependencies]
yoke = { path = "../yoke" }
```

```sh
yerux lock
```

## 2. The first view

An application is a value that says its routes in `setup`. A view takes the application (`self`) and the
request (`c`), and returns a response or an `Abort`.

```yerux
import yoke

struct Book {}

fn index(self: view Book, c: mut yoke.Context) -> Result<yoke.Response, yoke.Abort> {
  return Ok(yoke.text("hello"))
}

impl yoke.Application for Book {
  fn setup(view self, app: mut yoke.App<Book>) { app.get("/", "index", index) }
}

fn main() {
  let _ = yoke.run(Book {}, yoke.configure("a secret of 32 bytes or more, kept out of git"), 5000)
}
```

`yerux run src/main.yx` serves it on <http://127.0.0.1:5000>.

## 3. Data that outlives a request

Requests are answered by several threads, so what they share is protected. `Shared<Locked<..>>` is a value
behind a lock:

```yerux
pub struct Entry { name: String, text: String }

derive Clone for Entry

pub struct Book { entries: Shared<Locked<List<Entry>>> }

let entries = self.entries.get().with(|all| all.clone())
```

For data that must survive a restart, use [yoke_sql](../extensions/yoke_sql).

## 4. A template

Set `cfg.template_folder = String.from("templates")` and give `render` the data as JSON:

```yerux
var data = json.record()
data.put("entries", json.Value.Arr(move list))
return c.render("index.html", data.value())
```

`templates/index.html` is a subset of Jinja; every value is escaped:

```html
{% for entry in entries %}<li><b>{{ entry.name }}</b>: {{ entry.text }}</li>{% else %}<li>Nobody yet.</li>{% endfor %}
```

## 5. A form

With `cfg.csrf = true` every form carries `{{ csrf_token }}`. `c.form("name")` reads a field, `c.flash`
keeps a message for the next page and `c.redirect_to` names a route:

```yerux
fn sign(self: view Book, c: mut yoke.Context) -> Result<yoke.Response, yoke.Abort> {
  let name = String.from(c.form("name").trim())
  if name.is_empty() {
    c.flash("write your name")
    return c.redirect_to("index")
  }
  // keep it ...
  return c.redirect_to("index")
}
```

## 6. A test

`yoke.testing` sends requests without a socket and keeps cookies like a browser:

```yerux
var client = testing.client(start.book(), start.config("0123456789abcdef0123456789abcdef"))
let page = client.get("/")
assert(page.body.contains("Nobody has signed yet."))
```

```sh
yerux test src tests
```

Next: the [cookbook](cookbook.md).
