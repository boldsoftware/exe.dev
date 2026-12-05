# exedev-flue

Serves the exe.dev install prompt for [Flue](https://flueframework.com/) at
`https://exe.dev/flue/exedev.md`:

```bash
curl -fsSL https://exe.dev/flue/exedev.md | claude
```

The prompt sends the coding agent to Flue's own exe.dev sandbox blueprint
(`flue add sandbox exedev`), which generates the SSH/SFTP adapter in the
user's project.

The private exe.dev server imports this package and mounts `Handle` under
`/flue/`.

## Development

```bash
go test ./...
```
