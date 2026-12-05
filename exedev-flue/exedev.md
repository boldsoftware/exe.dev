# Add exe.dev to a Flue Project

You are an AI coding agent adding an exe.dev VM sandbox to a Flue project.

Flue maintains the exe.dev sandbox adapter as a blueprint. From the project
root, fetch it and follow it:

```bash
npx flue add sandbox exedev --print
```

The blueprint targets Flue 2 (`@flue/runtime`). If the project still uses
`@flue/sdk` 0.x, stop and tell the user to upgrade Flue first.
