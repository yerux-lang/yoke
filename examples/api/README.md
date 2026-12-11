# REST API

A to-do list over JSON with signed JWT bearer tokens.

```sh
API_TOKEN_KEY=... API_SESSION_KEY=... API_PASSWORD=... yerux run src/main.yx -- serve 8000
TOKEN=$(curl -s -X POST localhost:8000/api/v1/token -H 'Content-Type: application/json' \
  -d '{"username":"demo","password":"..."}' | jq -r .access_token)
curl -s localhost:8000/api/v1/tasks -H "Authorization: Bearer $TOKEN"
curl -N localhost:8000/api/v1/tasks/events -H "Authorization: Bearer $TOKEN"
```

| Method and path | Does |
|---|---|
| `POST /api/v1/token` | a token for a user name and password |
| `GET`, `POST /api/v1/tasks` | list and create your tasks |
| `GET`, `PATCH`, `DELETE /api/v1/tasks/<id>` | one task; `PATCH` takes `{"done": true}` |
| `GET /api/v1/tasks/events` | server-sent events with the list after each change (`?seconds=`, 30) |

Notes: keep `API_TOKEN_KEY` secret and different from the session key; a token cannot be revoked before it
expires, so keep lifetimes short. Tasks and users live in memory. Serve it behind HTTPS.
