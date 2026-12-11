# 5. The blog

<!-- examples/flaskr/src/blog.yx -->
```yerux
pub fn register_routes(app: mut yoke.App<state.Flaskr>) {
  app.get("/", "index", index)
  app.route("GET,POST", "/create", "create", create)
  app.route("GET,POST", "/<int:id>/update", "update", update)
  app.post("/<int:id>/delete", "delete", delete)
}
```

## The list

`select_related` brings the author of each post in the same query:

<!-- examples/flaskr/src/blog.yx -->
```yerux
fn index(site: view state.Flaskr, c: mut yoke.Context) -> Result<yoke.Response, yoke.Abort> {
  let rows = match site.data.query("post").select_related("author").order_by("-id").limit(20).all() {
    Ok(found) => { found.clone() }
    Err(why) => { return Err(yoke.abort_with(500, why)) }
  }
  var posts = List<json.Value>.new()
  for i in 0..rows.len() {
    var post = json.record()
    post.put_int("id", rows.at(i).id)
    post.put_int("author_id", rows.at(i).int("author"))
    post.put_str("username", rows.at(i).text("author__username"))
    post.put_str("title", rows.at(i).text("title"))
    post.put_str("body", rows.at(i).text("body"))
    posts.push(post.value())
  }
  var page = json.record()
  page.put("posts", json.Value.Arr(move posts))
  return c.render("blog/index.html", page.value())
}
```

<!-- examples/flaskr/templates/blog/index.html -->
```html
{% extends 'base.html' %}
{% block title %}Posts{% endblock %}
{% block header %}
<h1>Posts</h1>
{% if g.user %}<a class="action" href="{{ url_for('blog.create') }}">New</a>{% endif %}
{% endblock %}
{% block content %}
{% for post in posts %}
<article class="post">
  <header>
    <h1>{{ post.title }}</h1>
    <div class="about">by {{ post.username }}</div>
    {% if g.user.id == post.author_id %}<a class="action" href="{{ url_for('blog.update', id=post.id) }}">Edit</a>{% endif %}
  </header>
  <p class="body">{{ post.body }}</p>
</article>
{% if not loop.last %}<hr>{% endif %}
{% endfor %}
{% endblock %}
```

## Writing

<!-- examples/flaskr/src/blog.yx -->
```yerux
fn create(site: view state.Flaskr, c: mut yoke.Context) -> Result<yoke.Response, yoke.Abort> {
  let user = auth.login_required(c)?
  if c.method.eq("POST") {
    if c.form("title").is_empty() {
      c.flash("Title is required.")
    } else {
      var values = List<(String, String)>.new()
      values.push((String.from("author"), "{user}"))
      values.push((String.from("created"), "{time.unix_secs()}"))
      values.push((String.from("title"), c.form("title")))
      values.push((String.from("body"), c.form("body")))
      let _ = site.data.add("post", values)?
      return c.redirect_to("blog.index")
    }
  }
  let data = json.record()
  return c.render("blog/create.html", data.value())
}
```

## Changing and deleting

Both start by checking that the post exists and is the visitor's own:

<!-- examples/flaskr/src/blog.yx -->
```yerux
// the post of the address, which must be the user's: 404 when there is none, 403 when it is someone else's
fn own_post(site: view state.Flaskr, c: view yoke.Context) -> Result<db.Row, yoke.Abort> {
  let user = auth.login_required(c)?
  let row = site.data.get_or_404("post", c.view_int("id"))?
  if row.int("author") != user { return Err(yoke.abort(403)) }
  return Ok(move row)
}
```

`form_values` takes only the named fields from the form, so a visitor cannot change the author:

<!-- examples/flaskr/src/blog.yx -->
```yerux
fn update(site: view state.Flaskr, c: mut yoke.Context) -> Result<yoke.Response, yoke.Abort> {
  let post = own_post(site, c)?
  if c.method.eq("POST") {
    if c.form("title").is_empty() {
      c.flash("Title is required.")
    } else {
      // only these two fields can be changed by the form
      let _ = site.data.change("post", post.id, yoke_sql.form_values(c, ["title", "body"]))?
      return c.redirect_to("blog.index")
    }
  }
  var current = json.record()
  current.put_int("id", post.id)
  current.put_str("title", post.text("title"))
  current.put_str("body", post.text("body"))
  var page = json.record()
  page.put("post", current.value())
  return c.render("blog/update.html", page.value())
}
```

<!-- examples/flaskr/src/blog.yx -->
```yerux
fn delete(site: view state.Flaskr, c: mut yoke.Context) -> Result<yoke.Response, yoke.Abort> {
  let post = own_post(site, c)?
  let _ = site.data.remove("post", post.id)?
  return c.redirect_to("blog.index")
}
```

[Next: tests](06-tests.md)
