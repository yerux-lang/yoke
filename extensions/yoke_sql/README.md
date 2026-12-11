# yoke_sql

A database for Yoke on Yurt's storage engine: a write-ahead log with fsync, crash recovery, indexes.

```yerux
import yoke_sql
import yurt.db

let data = yoke_sql.open("app.db")?
let _ = data.migrate(plan())?

let row = self.data.get_or_404("note", c.view_int("id"))?
let id = self.data.add("note", yoke_sql.form_values(c, ["title"]))?        // 422 when invalid
let page = self.data.page_json(c, self.data.query("note").order_by("-id"), 20, [])?
```

`form_values` takes only the fields you name, so a visitor cannot set other columns; name in `hidden` what
JSON must not carry. It is not SQL: models and queries are those of `yurt.db`, in memory with one process per
file. Add `yurt` to your dependencies from `https://github.com/yerux-lang/yurt.git`.

## Migrations (as Flask-Migrate)

```yerux
cli.command("db", "database migrations", |app, args| yoke_sql.manage(app.data, plan(), models(), args))
```

| Command | Does |
|---|---|
| `db upgrade` | applies the pending migrations, all or none |
| `db current`, `db history` | the last applied migration; every one with its state |
| `db migrate LABEL [FILE]` | writes the migration that takes the plan to the models of the code (`yurt.migrations`) |
| `db check` | exit code 1 when the models have changes with no migration, for CI |
| `db dump FILE`, `db restore FILE` | the rows as JSON, and back into the same schema |

A migration is Yerux code: add the written file to your program and to the plan. There is no `downgrade`: copy
the database files (`app.db` and `app.db.wal`) before an upgrade.
