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
