# Migrating to 1.0

From 0.9.0 there is nothing to change in the usual application; sessions stay signed in.

## Before anything

Use Yerux 3.11.0 or newer (streaming routes need `Stream.add_header` of `std.http.server`).

## Changes since earlier releases

| Since | What changed | What to do |
|---|---|---|
| 0.7.1 | answers that carry a session or a cookie are sent with `Cache-Control: no-store` | nothing |
| 1.0 | `Config` has new fields (`values`, `trusted_hosts`, `trust_proxy`) | build it with `yoke.configure`, not a struct literal |
| 1.0 | `run` of the command line takes `--host` and `--port` too | nothing |
| 1.2.1 | streaming routes check `trusted_hosts`, and at most `max_streams` (32) streams are open at once (security) | list your hosts; raise `max_streams` if you need more |
| 1.3.0 | needs Yerux 3.11.0; streams send the security headers with a plain `out.start` too | replace a default with `out.add_header` and `c.start_stream` |
| 1.4.0 | secret key rotation, several proxies, domain and SameSite of the session cookie | nothing |
| 1.5.0 | templates call functions and tests of the application | nothing |
| 1.6.0 | many more template tags and filters; comparisons with decimals give the right branch | nothing |
| 1.7.0 | template expressions are read whole: what is not understood is now an error; request helpers | nothing |
| 1.8.0 | cookie attributes, request headers and languages, conditional answers, `from_envvar` | nothing |
| 1.9.0 | set blocks, `namespace()`, more filters, JSON settings; a form with too many parts gets 413 | nothing |
| 1.10.0 | `run --reload`, a `debug` setting (off unless set), more application and request functions | nothing |

If your application uses Yurt's engine through `yoke_sql`, read
[Yurt's migration guide](https://github.com/yerux-lang/yurt/blob/main/docs/MIGRATION.md): `db.open` refuses a
second open of the same file since Yurt 0.9.

## Worth adopting

- Configuration classes (`yoke.Settings`) and settings of your own (`cfg.set`, `c.setting`).
- `trusted_hosts` and `trust_proxy` behind a proxy, then `c.external_url` for links in mails.
- `app.any_errorhandler`, and one per blueprint for APIs.
- `cli.load_env(".env")`.
