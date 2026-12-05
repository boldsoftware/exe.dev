# Package Purpose

Serves `exedev.md`, the install prompt users `curl` from
`https://exe.dev/flue/exedev.md`. `serve.go` embeds it and `exed` mounts the
handler under `/flue/` (in `execore/exe-web.go`).

The exe.dev sandbox adapter itself is Flue's blueprint
(`flue add sandbox exedev`), maintained upstream; this package only points to
it.

# General Rules

`exedev.md` is read by coding agents (claude, codex, opencode, ...). Treat it
like a public API: keep it short, prescriptive and unambiguous, and keep the
URL working.
