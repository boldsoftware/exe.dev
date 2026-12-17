# exe.dev extension for Gemini CLI

The official [exe.dev](https://exe.dev) extension for Gemini CLI. It connects Gemini CLI to exe.dev's hosted MCP server, so Gemini CLI can list your VMs, create new ones, and run commands on them, and it teaches Gemini CLI the exe.dev CLI so it can work on your VMs over SSH.

exe.dev gives you Linux VMs with persistent disks, instant HTTPS, and built-in auth, managed entirely over SSH.

The same folder is also the exe.dev plugin for [Google Antigravity](https://antigravity.google), with the same MCP tools and skills.

## Install

```
gemini extensions install https://github.com/boldsoftware/exe-gemini-extension
```

Then sign in: start `gemini`, run `/mcp auth exe-dev`, and your browser opens to connect your exe.dev account. Ask Gemini CLI to "list my exe.dev VMs" to check it worked.

## Install in Antigravity

```
agy plugin install https://github.com/boldsoftware/exe-gemini-extension
```

The plugin installs enabled. When Antigravity connects to the MCP server, it prompts you to sign in to your exe.dev account in your browser.

Antigravity reads its own files: the manifest `.antigravity-plugin/plugin.json`, the logo `assets/logo.png`, and `mcp_config.json`, which points the `exe-dev` server at `https://exe.dev/mcp/antigravity`. It does not read `gemini-extension.json`, the Gemini CLI manifest. Both load the same `skills/` folder, so the rest of this page applies to Antigravity too, apart from the server URL.

## What the extension contains

- **One MCP server**, `exe-dev`, at `https://exe.dev/mcp/gemini`. It speaks the Model Context Protocol over Streamable HTTP and signs you in with OAuth in your browser. It exposes four tools: `get_cli_help`, `list_vms`, `create_vm`, and `run_vm_command`.
- **Two skills.** `exe-dev-mcp` tells Gemini CLI how to use those tools carefully, including asking before anything billable or destructive. `using-exe-dev` is exe.dev's [agent skill](https://exe.dev/docs/agent-skill): the CLI quick reference, first-time signup, and how to work on a VM directly over SSH.

## What the tools can do

- `list_vms` and `get_cli_help` only read.
- `create_vm` creates a VM on your exe.dev account, billed under your plan. It can start the VM from a named container image, run a setup script on its first boot, and send a first prompt to Shelley, the coding agent on the VM.
- `run_vm_command` runs any shell command on a VM your account can access. It can change or delete data on that VM, and it can reach any network address the VM can reach, not only exe.dev.
- The tools act as the exe.dev account you sign in with.

The extension has no hooks, scripts, or bundled code. The `using-exe-dev` skill can have Gemini CLI run `ssh`, `scp`, and `tmux` on your machine. `ssh` and `scp` connect to exe.dev and to VMs at `<vm>.exe.xyz`. Through `ssh exe.dev`, Gemini CLI can create and delete VMs.

## Develop and test

From the folder that contains this one:

```
gemini extensions validate ./exe-gemini-extension
gemini extensions link ./exe-gemini-extension
```

Validate the Antigravity plugin from the same place:

```
agy plugin validate ./exe-gemini-extension
```

The `using-exe-dev` skill is a copy of [`skill/SKILL.md`](https://github.com/boldsoftware/exe.dev/blob/main/skill/SKILL.md) in `boldsoftware/exe.dev`, so people who use the extension and people who install the skill on its own read the same guidance. Change the original and copy it here; a check keeps the two identical.

## Releases

Gemini CLI treats the newest commit on the default branch of `boldsoftware/exe-gemini-extension` as the latest version of the extension. Users who installed it from the URL above get it with `gemini extensions update exe-dev`; the `version` in `gemini-extension.json` does not decide whether an update is available.

For Antigravity users, raise `version` in `.antigravity-plugin/plugin.json` with every change you want them to receive; installed copies use it to detect updates.

## Links

- [exe.dev docs](https://exe.dev/docs) and the [MCP server page](https://exe.dev/docs/mcp)
- [Getting help](https://exe.dev/docs/getting-help)
- [Privacy notice](https://exe.dev/docs/privacy-notice) and [terms of service](https://exe.dev/docs/terms-of-service)
