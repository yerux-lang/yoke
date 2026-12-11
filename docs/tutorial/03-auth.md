# 3. Blueprints and accounts

A **blueprint** is a function that adds routes under a prefix and a name. `url_for("auth.login")` uses that
name.

<!-- examples/flaskr/src/auth.yx -->
```yerux
pub fn register_routes(app: mut yoke.App<state.Flaskr>) {
  app.before_request(load_logged_in_user)
  app.route("GET,POST", "/register", "register", register)
  app.route("GET,POST", "/login", "login", login)
  app.post("/logout", "logout", logout)
}
```

## Register

Checking and hashing happen in the model, and `distinct` refuses a taken name:

<!-- examples/flaskr/src/auth.yx -->
```yerux
fn register(site: view state.Flaskr, c: mut yoke.Context) -> Result<yoke.Response, yoke.Abort> {
  if c.method.eq("POST") {
    var values = List<(String, String)>.new()
    values.push((String.from("username"), c.form("username")))
    values.push((String.from("password"), c.form("password")))
    // the model checks both values and hashes the password
    match site.data.engine().insert("user", values) {
      Ok(_) => { return c.redirect_to("auth.login") }
      Err(_) => { c.flash("Choose a free username and a password of 8 characters or more.") }
    }
  }
  let data = json.record()
  return c.render("auth/register.html", data.value())
}
```

## Log in and out

The session is a signed cookie. It holds only the id of the user:

<!-- examples/flaskr/src/auth.yx -->
```yerux
fn login(site: view state.Flaskr, c: mut yoke.Context) -> Result<yoke.Response, yoke.Abort> {
  if c.method.eq("POST") {
    let username = c.form("username")
    let password = c.form("password")
    match site.data.engine().first("user", "username", username) {
      Some(row) => {
        if crypto.verify_password(password, row.text("password")) {
          // a new session, so that nothing set before logging in survives
          c.session_clear()
          c.session_set("user_id", "{row.id}")
          return c.redirect_to("blog.index")
        }
      }
      None => {}
    }
    // the same answer for a wrong name and a wrong password
    c.flash("Incorrect username or password.")
  }
  let data = json.record()
  return c.render("auth/login.html", data.value())
}
```

<!-- examples/flaskr/src/auth.yx -->
```yerux
fn logout(_site: view state.Flaskr, c: mut yoke.Context) -> Result<yoke.Response, yoke.Abort> {
  c.session_clear()
  return c.redirect_to("blog.index")
}
```

## Who is asking

A hook before every request puts the signed-in user in `g`, where views and templates see it:

<!-- examples/flaskr/src/auth.yx -->
```yerux
// runs before every request: who is signed in, kept in `g`
fn load_logged_in_user(site: view state.Flaskr, c: mut yoke.Context) -> Result<Option<yoke.Response>, yoke.Abort> {
  var id = 0
  match c.session_get("user_id") {
    Some(stored) => { if !stored.parse_int(id) { return Ok(None) } }
    None => { return Ok(None) }
  }
  match site.data.engine().get("user", id) {
    Some(row) => {
      var user = json.record()
      user.put_int("id", row.id)
      user.put_str("username", row.text("username"))
      c.set_g("user", user.value())
    }
    None => {}
  }
  return Ok(None)
}
```

Views that need a user ask for it, and `?` sends everyone else to the login page:

<!-- examples/flaskr/src/auth.yx -->
```yerux
/// The id of the signed-in user. For views that need one: `?` sends the others to the login page.
pub fn login_required(c: view yoke.Context) -> Result<Int, yoke.Abort> {
  match c.g("user") {
    Some(user) => {
      match json.get_int(user, "id") {
        Some(id) => { return Ok(id) }
        None => {}
      }
    }
    None => {}
  }
  return Err(yoke.redirect_instead(c.url_for("auth.login")?))
}
```

[Next: templates](04-templates.md)
