# Chat

Rooms over WebSocket: `app.sock` for the connection, `yoke.rooms` to pass messages between connections.

```sh
yerux run src/main.yx                                   # two visitors talk, no browser
CHAT_SECRET_KEY=... yerux run src/main.yx -- serve 5000 # then open http://localhost:5000 in two tabs
yerux test src tests
```
