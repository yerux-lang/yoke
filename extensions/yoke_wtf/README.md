# yoke_wtf

```yerux
let form = yoke_wtf.form()
  .text("name").required().length(2, 32)
  .email("email").required()
  .password("password").length(8, 100)
  .password("again").equal_to("password")

match form.validate_on_submit(c) {
  Some(bound) => { if bound.is_valid() { .. bound.text("name") .. } }
  None => {}
}
let html = form.render(c, form.empty(), "/join", "Join")?
```

Fields: `text`, `password`, `email`, `integer`, `checkbox`, `textarea`, `select`, `hidden`; rules: `required`,
`length`, `range`, `equal_to`, `label`, and your own with `bound.reject`. `render` escapes everything, keeps
what was typed except passwords and carries the CSRF token; turn `cfg.csrf` on so that it is checked.
