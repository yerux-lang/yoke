# Changelog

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
