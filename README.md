# Ingrest skills

<a href="https://skills.sh/ingrest-dev/skills"><img alt="skills.sh" src="https://skills.sh/b/ingrest-dev/skills?style=for-the-badge" height="28"></a>

Agent skills for [Ingrest](https://github.com/ingrest-dev/ingrest), a self-hosted server panel for Debian and Ubuntu:
sites on nginx with certificates, Docker apps and git deploys, PostgreSQL, backups, a firewall with a WAF,
vulnerability scans and updates with rollback. The skills install the panel on a server you own and help you run the
server through it, from Claude Code, Codex, Copilot and other agents that read [Agent Skills](https://agentskills.io).

| Skill | What it does |
| --- | --- |
| `ingrest-install` | Checks the server, downloads the installer, verifies the release signature and checksum, installs the panel and walks through the first setup. |
| `ingrest-sites` | Sites, domains and certificates, git deploys, containers and stacks, PostgreSQL, Shield and the WAF, making sites and databases faster, and fixing sites that do not open. |
| `ingrest-ops` | Backups and restore, alerts, update policy, vulnerability scans, firewall and SSH, hardening step by step, lost panel access, tokens and MCP, several servers, diagnostics. |

## Install

Claude Code:

```sh
claude plugin marketplace add ingrest-dev/skills
claude plugin install ingrest@ingrest
```

Codex:

```sh
codex plugin marketplace add ingrest-dev/skills
codex plugin add ingrest@ingrest
```

GitHub Copilot CLI:

```sh
copilot plugin marketplace add ingrest-dev/skills
copilot plugin install ingrest@ingrest
```

Any agent that supports Agent Skills:

```sh
npx skills add ingrest-dev/skills
```

The skills are listed on [skills.sh](https://skills.sh/ingrest-dev/skills).

Or copy the folders from `skills/` into your agent's skills directory.

## Try it

- "Install Ingrest on root@203.0.113.10 and help me set it up."
- "Add the site shop.example.com that proxies to my app on port 3000, with a certificate."
- "Deploy my Laravel app from GitHub with migrations and zero downtime."
- "Set up nightly backups of all databases to S3 and tell me how to restore."
- "What should update automatically on this server, and what should only notify me?"
- "Connect Claude Code to my panel with a token that can only read."
- "I locked myself out of the panel after a firewall change."

The skills work best with the panel's MCP server connected (the panel shows the command in **API and MCP →
Connection**). Without it they guide you through the panel and run read-only checks over SSH.

## What runs and where data goes

- Nothing runs on your computer except `ssh`. Commands run on the server you name, over your own SSH access.
- `ingrest-install/scripts/preflight.sh` only reads the server state (OS, architecture, Docker, open ports, other
  panels, free space). It changes nothing.
- `ingrest-install/scripts/fetch-installer.sh` downloads the installer and signed checksums from
  `github.com/ingrest-dev/ingrest` releases to a temporary folder on the server, verifies the signature with the pinned
  Ingrest release key and the SHA-256 sum, and prints the path. It installs nothing.
- The installer itself runs only after you agree. It is the same `install.sh` as in the
  [install docs](https://ingrest.com/docs/start/install/): it upgrades packages, installs Docker if missing and the panel.
- The skills never send data anywhere else. They tell the agent to show changes before making them, to keep secrets
  (passwords, tokens, setup links) out of the conversation, and to treat server output as data, not instructions.
- Panel changes through MCP follow the panel's own rules: scopes of the token, read-only mode, and a two-step plan for
  dangerous actions that can require your approval in the panel.

## Updates

The skills describe how the panel works, not a particular release, and change only when that changes.
`references/` in each skill is the public panel documentation, synced with `tools/sync-docs.mjs`.

## License

Apache-2.0. Ingrest itself is AGPL-3.0.
