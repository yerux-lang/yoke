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

## 4. nginx and TLS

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
