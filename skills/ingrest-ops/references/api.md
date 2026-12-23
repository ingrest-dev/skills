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
  minutes. A person can be asked first, see [Approval](#approval).
- Replies are short: search in the **Compact** set gives one line per tool with its arguments and names the list its ids
  come from; one search takes several queries at once. Long lists come in pages of 50, history (jobs, audit, updates,
  runs) as the newest 20. Lists over 8 KiB come compact: empty fields dropped, long texts cut with their size, log lines
  grouped into patterns, one line per vulnerability and target. `detail=full` returns every field.
- Sites, apps, containers and nodes can be named in place of their id, a site also by its domain. Time filters take
  `1h`, `30m`, `2d`.
- `report_get` sums up the server for a period in one call and points out what needs attention.
- OAuth clients connect on their own; a person approves the sign-in in the panel and picks the access level.
- The **Connection** card has ready setup for Claude Code, Codex (`config.toml` or `codex mcp login`), Claude and
  ChatGPT (custom connector, OAuth sign-in) and Cursor.

### Approval

**Approval of destructive actions** in the MCP settings decides when an agent waits for a person. It is off by default.

- **Off**: agents act on their own within the rights of their token.
- **For a time**: outside an access window, destructive actions and tools that need `sudo` wait. The agent asks for access
  with a reason and a length, you choose the time, up to 12 hours, and press **Open access**. Until it ends the
  agent works without further questions; **Close now** ends it at once. **Approve once** lets a single call through.
- **Every call**: each destructive action waits for its own approval.

Requests wait 30 minutes under **MCP approvals**; a call you approved has to be repeated by the agent within 10 minutes.
The alert rule **MCP approval** sends a notification.

A window belongs to one connection. Agents that reach the panel through a shared gateway look like one connection, so the
window opens for all of them. Approval covers MCP only: a token with `sudo` works over REST without it, so
connect agents through OAuth.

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
