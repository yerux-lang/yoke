# Bookmarks

An HTML site and a JSON API in one application: sessions, flashed messages, CSRF on the forms and a bearer
token on the API, a class-based view, template macros, a signal, logging, error handlers, request and teardown
hooks, commands and settings per environment.

```sh
yerux test src tests
yerux run src/main.yx -- routes
BOOKMARKS_SECRET='32 or more private random bytes' BOOKMARKS_TOKEN=secret YOKE_ENV=development \
  yerux run src/main.yx -- run 5000
```

`config.toml` applies everywhere and `config.<YOKE_ENV>.toml` over it. The sign-in asks only for a name: it
shows sessions, not authentication. Bookmarks live in memory.
