# Changelog

## 0.5.0

- `yoke.jsonify`, `jsonify_status`, `make_response`, `redirect_with` and `abort_json`; `c.is_json` and
  `c.wants_json`.
- Fixed: an included template no longer takes the blocks of the including page, and can itself `extends`
  (it failed with "include each other without end"). Variables set inside it do not leak out.

## 0.4.0

- Class-based views: `yoke.View` with `before`, `get`, `post`, `put`, `patch` and `delete`; `app.add_view`.
- Signals: `app.connect`, `c.emit` and the request, template and flash signals.
- Logging: `c.debug`, `info`, `warn`, `error`, `app.log_sink`, `cfg.log_level`, `cfg.access_log`
  (`YOKE_LOG_LEVEL`, `YOKE_ACCESS_LOG`); 500 answers are logged.
- Templates: `macro`, `import ... as` and `from ... import`.
- Example `bookmarks` uses a view class, macros, a signal and logging.

## 0.3.0

- `app.put`, `app.patch`, `app.delete`; `OPTIONS` is answered with `204` and `Allow`.
- `<float:x>` and `<uuid:x>` converters (a value that does not convert is a 404).
- `app.context_processor`, `c.flash_as(category, message)` and `flashes` in templates.
- `c.send_from_directory(directory, name, download_name)`.
- `yoke.route_list(app)`.
- Test client: `delete`, `put_json`, `patch_json` and `request_with` extra headers.
- `app.teardown_request` and `app.csrf_exempt(endpoint_or_blueprint)`.
- `yoke.cli`: `run`, `routes`, `help` and the application's own commands.
- `cfg.from_environment(directory)`: `config.toml`, `config.<YOKE_ENV>.toml` and `YOKE_*` variables.
- Example `bookmarks`: HTML and JSON API.

## 0.2.0

- Templates: filters, `set`, `for`/`else`, `<` `<=` `>` `>=` `in` and `super()`.
- Cookies: `set_cookie`, `delete_cookie` and signed cookies bound to their name, with expiry.
- `before_blueprint_request`: a hook for the views of one blueprint.
- Test client: `follow` and `cookie`.
- Example `todo`; the Flaskr example is now `blog`.
- CI installs Yerux 2.0.0.

- Add binary attachment storage and typed `YOKE_*` overrides for TOML and environment-only configuration.

## 0.1.0

- Initial standalone package with routing and blueprints, templates, configuration, signed sessions and opt-in CSRF protection.
