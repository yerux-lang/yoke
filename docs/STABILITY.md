# API stability

Yoke follows [semantic versioning](https://semver.org/) from 1.0.0 on: a minor or patch release does not remove
or change anything listed below, and a major release says how to move ([migration guide](MIGRATION.md)).
`1.0.0-rc1` is a release candidate: the API is meant to be final, and only a defect changes it before 1.0.0.

## What the promise covers

- Every line of [API.txt](API.txt), Yoke's and its extensions': public functions, types, methods and trait
  methods. `check.sh` regenerates it from the sources (`tools/api.sh`) and fails when they differ.
- The fields programs read or set directly: `Context` `method`, `path`, `endpoint`, `headers`, `body`, `args`,
  `fields`, `files` and `view_args`; every field of `Config`; `Abort` `status`; `Event` and `LogRecord`.
  `Response` is the type of `std.http.server` and follows Yerux.
- **Sessions**: a cookie signed by an earlier release (from 0.9.0 on) is still read.
- The commands of `yoke.cli` and their exit codes.
- The behaviour the README and these docs describe.

## What it does not cover

- The module `template` and the names listed in `tools/internal`: public only so that the library's own modules
  can call them.
- Any other field of a public type.
- The exact text of error pages and log lines.

## What a minor release may do

Add functions, types, methods with a default and settings. A security fix may tighten behaviour (refuse a
request that was accepted); the changelog says so.

## Yerux

Each release states the oldest Yerux it needs. Raising that minimum is a minor release, not a patch.
