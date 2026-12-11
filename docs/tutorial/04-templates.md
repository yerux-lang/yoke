# 4. Templates and static files

The syntax is Jinja's. `base.html` is the frame of every page:

<!-- examples/flaskr/templates/base.html -->
```html
<!doctype html>
<meta charset="utf-8">
<title>{% block title %}{% endblock %} - Flaskr</title>
<link rel="stylesheet" href="{{ url_for('static', filename='style.css') }}">
<nav>
  <h1><a href="{{ url_for('blog.index') }}">Flaskr</a></h1>
  <ul>
    {% if g.user %}
      <li><span>{{ g.user.username }}</span>
      <li><form action="{{ url_for('auth.logout') }}" method="post">
        <input type="hidden" name="csrf_token" value="{{ csrf_token }}"><button>Log Out</button>
      </form>
    {% else %}
      <li><a href="{{ url_for('auth.register') }}">Register</a>
      <li><a href="{{ url_for('auth.login') }}">Log In</a>
    {% endif %}
  </ul>
</nav>
<section class="content">
  <header>{% block header %}{% endblock %}</header>
  {% for message in get_flashed_messages() %}<div class="flash">{{ message }}</div>{% endfor %}
  {% block content %}{% endblock %}
</section>
```

A page fills the blocks. `csrf_token` is there because the configuration turned CSRF protection on; every
form that posts must carry it:

<!-- examples/flaskr/templates/auth/register.html -->
```html
{% extends 'base.html' %}
{% block title %}Register{% endblock %}
{% block header %}<h1>Register</h1>{% endblock %}
{% block content %}
<form method="post">
  <input type="hidden" name="csrf_token" value="{{ csrf_token }}">
  <label for="username">Username</label>
  <input name="username" id="username" required>
  <label for="password">Password</label>
  <input type="password" name="password" id="password" required>
  <input type="submit" value="Register">
</form>
{% endblock %}
```

`auth/login.html` is the same with other words. Values are escaped when they are written.

Files in `static/` are served under `/static/`, and `url_for('static', filename=...)` writes their
address. Copy [style.css](../../examples/flaskr/static/style.css).

[Next: the blog](05-blog.md)
