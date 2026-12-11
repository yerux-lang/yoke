# 7. Running and deploying

`main.yx` is the command line: with `run PORT` it serves, with `db ...` it manages the database.

<!-- examples/flaskr/src/main.yx -->
```yerux
fn run() -> Int {
  let args = env.args()
  if args.len() == 1 { return demonstrate() }
  let data = match yoke_sql.open("flaskr.db") {
    Ok(found) => { move found }
    Err(problem) => { print(problem); return 1 }
  }
  // `db upgrade`, `db current`, ... as `flask db`
  if args.at(1).eq("db") {
    var rest = List<String>.new()
    for i in 2..args.len() { rest.push(args.at(i).clone()) }
    return yoke_sql.manage(data, schema.plan(), migrations.models(), rest)
  }
  if args.len() == 3 && args.at(1).eq("run") {
    var port = 0
    if !args.at(2).parse_int(port) { print("bad port"); return 2 }
    let secret = match env.get("FLASKR_SECRET_KEY") {
      Some(found) => { move found }
      None => { print("set FLASKR_SECRET_KEY to a secret of at least 32 bytes"); return 2 }
    }
    var cfg = factory.config(secret)
    // YOKE_SECURE_COOKIES=true behind HTTPS, and the other YOKE_* settings
    match cfg.from_env() {
      Ok(_) => {}
      Err(problem) => { print(problem); return 2 }
    }
    match factory.create_app(move data) {
      Ok(app) => { return yoke.run(move app, move cfg, port) }
      Err(problem) => { print(problem); return 1 }
    }
  }
  print("usage: run PORT | db upgrade | db current | db history | db dump FILE | db restore FILE")
  return 2
}
```

```sh
export FLASKR_SECRET_KEY="$(openssl rand -hex 32)"
yerux run src/main.yx -- run 5000
```

For a release, `yerux build --release` makes one binary; ship it with `templates/` and `static/`. Put it
behind a proxy that terminates TLS and set `YOKE_SECURE_COOKIES=true`. The secret key signs the sessions:
keep it out of version control, and changing it signs everyone out. Back up the database with
`db dump FILE`, with the server stopped.
