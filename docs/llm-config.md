# LLM Tool Configuration

How this repository manages Claude, Codex, and Copilot configuration. Read this
before editing MCP servers, instruction fragments, or tool settings. The
repository-wide rules in [AGENTS.md](../AGENTS.md) still apply.

## Instruction Files

Global instructions are assembled from the `llm-instructions-*` fragments in
`files/.chezmoitemplates/`. Edit the fragment, not the per-tool file that
includes it. The per-tool names must be `CLAUDE.md` and `AGENTS.md` in
uppercase, because the tools won't find other casing on Linux.

The Semble and AWS fragments are copied from upstream. Refresh them with
`just semble-sync-instructions` and `just aws-sync-rules` instead of editing
them by hand.

The AWS fragment is not in the global instructions. It renders into the
`aws-guidance` skill (`files/dot_agents/skills/aws-guidance/`), so it loads only
for AWS work. Edit the skill's `description` to change when that happens. Every
tool that reads `~/.agents/skills` can see it.

## MCP Servers

Canonical MCP server definitions live in
`files/.chezmoitemplates/llm-mcp-base.yml.tmpl`, tagged with `tools:` and
`platforms:`. Each tool's server list is generated from that file.

To remove a server from a tool, untag it: take the tool out of the server's
`tools` list and apply. Any live entry whose name is still in the base file is
fully owned, so the next apply deletes it.

Do not delete a server's whole entry first. Without it, chezmoi can't tell the
live entry from one that another process injected (such as Codex's
`node_repl`), so it stays in files that were already applied. Untag, apply, then
delete the unreferenced entry.

## Merged Configuration Files

Several live files mix declared preferences with tool-owned runtime state (auth,
sessions, caches, trust). They use chezmoi `modify_` scripts, not full-file
templates, so `chezmoi apply` merges the owned fields and preserves the rest.

A `modify_` file that contains the `chezmoi:modify-template` marker must NOT use
the `.tmpl` extension. The extension triggers a first-pass render before
`.chezmoi.stdin` is populated, which fails. The marker alone makes chezmoi treat
the file as a template with stdin available.

| Target | Managed (owned) | Preserved (live-only) |
| --- | --- | --- |
| `~/.config/claude/settings.json` | Keys in `claude-settings-owned.json.tmpl`, and `enabledPlugins` entries under `@claude-plugins-official` | Any other key (e.g. `effortLevel` and `hooks`), and `enabledPlugins` entries from other marketplaces |
| `~/.claude.json` | `mcpServers` (tag `claude`) | Everything else (auth, caches, sessions, `projects`, ...) |
| `~/Library/Application Support/Claude/claude_desktop_config.json` | `mcpServers` (tag `claude`, command-based servers only) | Everything else |
| `~/.config/codex/config.toml` | Keys in `codex-config-owned.toml.tmpl`, `notify` (macOS), `sandbox_workspace_write`, and `mcp_servers` (tag `codex`) | Everything else, including `model`, `approval_policy`, `sandbox_mode`, `projects`, `plugins`, `marketplaces`, other `desktop` or `features` keys, and the `node_repl` and `computer-use` MCP entries that the ChatGPT app injects |
| `~/.config/copilot/settings.json` | Keys in `copilot-settings-owned.json.tmpl` | Everything else |

The owned-key files are in `files/.chezmoitemplates/`. Removing a key from one
stops managing it but does not delete it from live files. The exception is
`enabledPlugins` under `@claude-plugins-official`: removing an entry there does
delete it, because the marketplace suffix marks who owns it.

Xcode keeps separate copies under
`~/Library/Developer/Xcode/CodingAssistant/`: `ClaudeAgentConfig/` for Claude
and `codex/` for Codex. They use the same shared templates, so a change to an
owned-key file or MCP tag reaches them too.

Copilot's `mcp-config.json` is the exception: it is a full-file template, so
live edits to it are overwritten.
