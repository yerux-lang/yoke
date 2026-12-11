# Todo

A complete small application: HTML forms with CSRF protection, flashed messages, a signed cookie that
remembers the filter, a JSON API and tasks kept in a JSON file.

```sh
yerux test src tests
yerux run                                      # a tour through the test client
TODO_SECRET_KEY='a random secret of 32 bytes or more' yerux run src/main.yx -- serve 5000
```

Open <http://127.0.0.1:5000>. `TODO_FILE` chooses the file (default `tasks.json`).
