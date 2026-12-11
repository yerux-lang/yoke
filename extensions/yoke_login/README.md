# yoke_login

```yerux
fn load(self: view Site, id: view String) -> Option<json.Value> { .. }   // None: no such user

yoke_login.init(app, load)                       // before the views
yoke_login.guard(blueprint, "login")             // that blueprint needs a user; others go to ?next=
let id = yoke_login.required(c)?                 // in a view: 401 for visitors
let _ = yoke_login.login_user(c, id, remember)?  // after checking the password
yoke_login.logout_user(c)
```

Templates see what `load` returned as `g.current_user`. The id lives in yoke's signed cookie session, and with
"remember me" also in a signed cookie of 30 days. Neither can be revoked from the server: a user that `load`
no longer returns is signed out, but a changed password does not end old sessions. Use `next_url` for the way
back; it only takes paths of this site. Serve over HTTPS with `secure_cookies`.
