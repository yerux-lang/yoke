# Deploying

A Yoke application is one program. This guide puts it behind nginx on a Linux server, run by systemd.

## 1. Build and copy

```sh
yerux build --release src/main.yx -o myapp
```

Copy the binary, `templates/` and `static/` to `/srv/myapp`, and give it its own user:

```sh
sudo useradd --system --home /srv/myapp myapp
sudo mkdir -p /srv/myapp && sudo chown myapp /srv/myapp
```

## 2. Settings and secrets

A configuration class says what production is:

```
impl yoke.Settings for Production {
  fn apply(view self, cfg: mut yoke.Config) {
    cfg.secure_cookies = true
    cfg.csrf = true
    cfg.trust_proxy = true
    cfg.trusted_hosts.push(String.from("example.org"))
    cfg.access_log = true
  }
}
```

The secret stays out of the repository, in a file only the service reads:

```sh
printf 'SECRET_KEY=%s\n' "$(openssl rand -hex 32)" | sudo tee /etc/myapp.env >/dev/null
sudo chmod 600 /etc/myapp.env
```

`YOKE_*` variables override the settings, and `YOKE_APP_<NAME>` sets one of your own.

### Rotating the secret key

Put the new key in `secret_key` and the old one in `secret_key_fallbacks` (or `YOKE_SECRET_KEY_FALLBACKS`, comma
separated, newest first). Sessions and signed cookies made with the old key are still read, and whatever is written
from then on is signed with the new one. A session is signed again only when it is written, so keep the old key for
`session_lifetime_s`. If a key leaked, do not keep it: replace it and let everyone sign in again.

### Proxies and the session cookie

With more than one proxy in front (a content network and then a balancer, say), set `proxy_hops` to their number so
that `c.remote_addr()` is the visitor and not the nearer proxy. `session_domain` shares the session with the
subdomains of a host and `session_samesite` is `Lax` unless you set `Strict` or `None`.

## Workers, limits and shutdown

One process serves with a fixed set of threads. The settings, as fields of `Config`, keys of `[yoke]` in TOML or
`YOKE_*` variables:

| Setting | Default | Meaning |
|---|---|---|
| `workers` | 4 | threads that serve requests, 1 to 256; each serves one connection at a time |
| `queue` | 16 | connections that may wait, for each worker |
| `read_timeout_ms` | 5000 | longest wait for more of a request, then 408 |
| `write_timeout_ms` | 5000 | longest wait for the client to take more of an answer |
| `idle_timeout_ms` | 5000 | longest wait for the next request of a kept connection |
| `max_body` | 1048576 | largest body, then 413 |

At most about `workers * (1 + queue)` connections are accepted at once; the rest wait, unaccepted, in the system's
backlog. A route table with WebSocket routes adds `max_sockets` threads, and one with streaming routes adds `max_streams`
(32): at most that many streams are open at once, the next gets 503. If you serve `server_for` with limits of your
own, keep `max_streams` below `workers`.

### Stopping in order

On every platform, `yoke.stop_handle()` gives a flag: pass a `share()` of it to `yoke.run_until` (or `serve_on`)
and call `request()` from a view or a thread of yours. No more connections are accepted, the requests in progress are
answered and `run_until` returns 0.

To stop on SIGTERM or SIGINT, as systemd does, import the optional module and run with it:

```
import yoke
import yoke.shutdown

env.exit(shutdown.run(Site {}, move cfg, 5000))
```

`shutdown.run` and `shutdown.run_at` exit with 0 after the requests in progress; a second signal ends the process at
once. The module links the system library, so a program that imports it builds for Linux and macOS (macOS has not
been run), not for Windows. `import yoke` alone links nothing. `cli.dispatch`'s `run` and
`yoke.run` leave the signals alone: SIGTERM ends them at once. A thread your program starts before `shutdown.run`
does not hold the signals and would still die of them.

There is one process. For more than one, run several services on different ports and let the proxy balance them;
keep sessions in the cookie then, because a `session_database` file has one owner.

## 3. systemd

```ini
[Unit]
Description=myapp
After=network.target

[Service]
User=myapp
WorkingDirectory=/srv/myapp
EnvironmentFile=/etc/myapp.env
ExecStart=/srv/myapp/myapp run --port 5000
Restart=on-failure
NoNewPrivileges=true
ProtectSystem=strict
ReadWritePaths=/srv/myapp
PrivateTmp=true

[Install]
WantedBy=multi-user.target
```

To let requests finish on `systemctl stop`, make `ExecStart` run a program that serves with `shutdown.run` (above) and
add `TimeoutStopSec=30`.

## 4. nginx and TLS

Yoke has no TLS of its own: the program speaks plain HTTP on the loopback and the proxy holds the certificate.

```nginx
server {
  listen 443 ssl;
  server_name example.org;
  ssl_certificate     /etc/letsencrypt/live/example.org/fullchain.pem;
  ssl_certificate_key /etc/letsencrypt/live/example.org/privkey.pem;
  client_max_body_size 1m;

  location / {
    proxy_pass http://127.0.0.1:5000;
    proxy_set_header Host $host;
    proxy_set_header X-Forwarded-Host $host;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_set_header X-Forwarded-For $remote_addr;
    proxy_http_version 1.1;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection $connection_upgrade;
    # server-sent events
    proxy_buffering off;
  }
}
map $http_upgrade $connection_upgrade { default upgrade; '' ''; }
```

`trust_proxy` believes the `X-Forwarded-*` headers, so the program must listen only on the loopback.

## 5. Data

With `cfg.session_database`, the file must be on a local disk, is opened by one process only, and is backed up with
the service stopped.

With `yoke_sql`, back up with `db dump FILE` while the service is stopped, and apply new migrations with
`db upgrade` after an update.

## Checklist

- [ ] a random secret of 32 bytes or more, in a private file
- [ ] HTTPS, `secure_cookies`, `csrf`, `trusted_hosts`
- [ ] debug logging off
- [ ] backups, and a restore tried once
- [ ] [security policy](../SECURITY.md) read
