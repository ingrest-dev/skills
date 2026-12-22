# MCP and API

> Ingrest docs. Online: https://ingrest.com/docs/server/api/

Everything the UI does is available through the API. **API and MCP** issues tokens and sets up the MCP server for AI
agents; **API reference** describes every operation (OpenAPI).

## Tokens

- **Create token**: the token starts with `igt_` and is shown once.
- Scopes by area: read or write, `*` for everything. The `sudo` and `mcp:destructive` scopes are granted only
  explicitly; `*` does not include them.
- An expiry and sources can be set: **Works only from** and **Never from** take addresses, networks, countries,
  providers (AS) or firewall lists. OAuth apps take the same sources (**Limit sources**).
- Write access to the firewall, SSH, the system, panel settings or runtime security equals root on the server.

Requests: `Authorization: Bearer igt_…`. Each operation in the reference names the scope it needs. If the public address
is on, tokens work on it, see [Panel access](access.md).

## MCP

The MCP server is on by default.

- **Tools**: **Compact** (the default) has 4 tools that find and call any operation; **Full** has a tool per operation. A
  connection can pick the other set with the `profile` parameter or `ingrest mcp --profile`.
- **Read-only** hides everything that changes the server.
- Dangerous actions run in two steps: the first call returns a plan with a preview of the change (only the fields that
  differ from the call; `detail=full` shows everything), the second with only its `plan_id` runs it. A plan lives 5
  minutes; with
  **Confirm destructive actions** (off by default) it waits 30 minutes for approval and then 10 minutes for the second call.
- Replies are short: search in the **Compact** set gives one line per tool with its arguments and names the list its ids
  come from; one search takes several queries at once. Long lists come in pages of 50, history (jobs, audit, updates,
  runs) as the newest 20. Lists over 8 KiB come compact: empty fields dropped, long texts cut with their size, log lines
  grouped into patterns, one line per vulnerability and target. `detail=full` returns every field.
- Sites, apps, containers and nodes can be named in place of their id, a site also by its domain. Time filters take
  `1h`, `30m`, `2d`.
- `report_get` sums up the server for a period in one call and points out what needs attention.
- **Confirm destructive actions**: the plan waits until a person approves it in the panel.
- OAuth clients connect on their own; a person approves the sign-in in the panel and picks the access level.
- The **Connection** card has ready setup for Claude Code, Codex (`config.toml` or `codex mcp login`), Claude and
  ChatGPT (custom connector, OAuth sign-in) and Cursor.

On the server itself, `sudo ingrest mcp` serves MCP over stdio through the local socket, with no token, with the `*` and
`sudo` scopes; with `--destructive`, dangerous tools are available too, still in two steps. The panel's MCP settings
(off, **Read-only**) apply here as well.

## Agent skills

[Ingrest skills](https://github.com/ingrest-dev/skills) teach an agent to install the panel and work with it: sites and
certificates, deploys, PostgreSQL, backups, updates, security, getting back in after lost access. They work in Claude Code,
Codex, Copilot and other agents that support Agent Skills. With MCP connected the agent acts through the panel; without
it, it guides you through the UI and runs read-only checks over SSH.

```sh
claude plugin marketplace add ingrest-dev/skills
claude plugin install ingrest@ingrest
npx skills add ingrest-dev/skills   # other agents
```

The skills are also listed on [skills.sh](https://skills.sh/ingrest-dev/skills).
