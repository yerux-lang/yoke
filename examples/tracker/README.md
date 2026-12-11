# Tracker

The large example: an application factory with configuration classes, blueprints, the extensions (database,
sessions, forms, rate limits, CORS, cache, mail, translations), live updates over WebSocket, JSON errors and a
command line.

```sh
yerux test src tests
TRACKER_SECRET_KEY=... yerux run src/main.yx -- run --port 5000
```
