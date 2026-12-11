# 6. Tests

The factory makes this short: each test gets an application on its own database in memory.

<!-- examples/flaskr/tests/flaskr.yx -->
```yerux
// each test has its own database in memory, with cheap password hashes
fn client(data: view db.Database) -> testing.Client<state.Flaskr> {
  let app = factory.create_app(yoke_sql.from(data)).unwrap()
  return testing.client(move app, factory.config(SECRET))
}
```

A form needs the CSRF token of the visitor, which the test client holds in its session:

<!-- examples/flaskr/tests/flaskr.yx -->
```yerux
// get the page of a form, then post the fields with its CSRF token
fn submit(client: mut testing.Client<state.Flaskr>, form: view String, target: view String, fields: view List<(String, String)>) -> yoke.Response {
  let _ = client.get(form)
  var sent = List<(String, String)>.new()
  sent.push((String.from("csrf_token"), client.session_value("_csrf").unwrap_or(String.new())))
  for i in 0..fields.len() { sent.push((fields.at(i).0.clone(), fields.at(i).1.clone())) }
  return client.post_form(target, sent)
}
```

<!-- examples/flaskr/tests/flaskr.yx -->
```yerux
test "writing needs a session and a token" {
  let data = db.test_database()
  var client = client(data)
  let refused = client.get("/create")
  assert_eq(refused.status, 302)
  assert(testing.header(refused, "Location").eq("/auth/login"))
  sign_up(client, "ada")
  let forged = client.post_form("/create", pairs("title", "x", "body", "y"))
  assert_eq(forged.status, 403)
  assert_eq(data.count("post"), 0)
}
```

```sh
yerux test src tests
```

The [testing guide](../testing.md) covers the rest of the client.

[Next: running and deploying](07-deploy.md)
