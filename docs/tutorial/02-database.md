# 2. The database

Models are declared in a migration, and the plan lists the migrations in order:

<!-- examples/flaskr/src/schema.yx -->
```yerux
fn tables() -> db.Migration {
  var user = List<db.Field>.new()
  user.push(db.text("username").distinct().limit(64))
  user.push(db.password("password"))

  var post = List<db.Field>.new()
  post.push(db.reference("author", "user"))
  post.push(db.integer("created").ordered_index())
  post.push(db.text("title"))
  post.push(db.long_text("body").optional())

  var ops = List<db.Op>.new()
  ops.push(db.Op.CreateModel(String.from("user"), move user))
  ops.push(db.Op.CreateModel(String.from("post"), move post))
  return db.migration("flaskr_0001", move ops)
}
```

<!-- examples/flaskr/src/schema.yx -->
```yerux
pub fn plan() -> List<db.Migration> {
  var steps = List<db.Migration>.new()
  steps.push(tables())
  return move steps
}
```

`db.password` stores a hash, never the password. `create_app` applies the plan, so a new installation
needs no extra step; `yerux run src/main.yx -- db upgrade` does the same by hand, and `db history` shows
what was applied.

[Next: blueprints and accounts](03-auth.md)
