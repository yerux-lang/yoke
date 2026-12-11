# 1. Layout and application factory

```
flaskr/
  yerux.toml
  src/       state.yx factory.yx schema.yx auth.yx blog.yx main.yx
  templates/ base.html auth/ blog/
  static/    style.css
  tests/     flaskr.yx
```

The package depends on Yoke, on its database extension and on Yurt, whose engine the extension uses:

<!-- examples/flaskr/yerux.toml -->
```toml
[package]
name = "flaskr"
version = "0.1.0"

[dependencies]
yoke = { path = "../.." }
yoke_sql = { path = "../../extensions/yoke_sql" }
yurt = { git = "https://github.com/yerux-lang/yurt.git", tag = "v1.0.0" }
```

An application in Yoke is a **value**: what all requests share. Here it is the database.

<!-- examples/flaskr/src/state.yx -->
```yerux
// What every request shares.
import yoke_sql

pub struct Flaskr { data: yoke_sql.Db }
```

## The factory

Flask's `create_app` builds an application from a configuration, so that tests and deployments can differ.
In Yoke it is two ordinary functions. One makes the configuration:

<!-- examples/flaskr/src/factory.yx -->
```yerux
pub fn config(secret: view String) -> yoke.Config {
  var cfg = yoke.configure(secret)
  cfg.template_folder = String.from("templates")
  cfg.static_folder = String.from("static")
  cfg.csrf = true
  return move cfg
}
```

The other makes the application from what it depends on, here a database that may be a file or live in
memory:

<!-- examples/flaskr/src/factory.yx -->
```yerux
/// The application on `data`, with its tables made.
pub fn create_app(data: yoke_sql.Db) -> Result<state.Flaskr, String> {
  let _ = data.migrate(schema.plan())?
  return Ok(state.Flaskr { data: move data })
}
```

Nothing is global, so a test can create as many independent applications as it likes. `impl
yoke.Application` says which routes the application has:

<!-- examples/flaskr/src/factory.yx -->
```yerux
impl yoke.Application for state.Flaskr {
  fn setup(view self, app: mut yoke.App<state.Flaskr>) {
    app.register_blueprint("/auth", "auth", auth.register_routes)
    app.register_blueprint("", "blog", blog.register_routes)
  }
}
```

[Next: the database](02-database.md)
