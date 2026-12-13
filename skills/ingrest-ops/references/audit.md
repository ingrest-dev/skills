# Audit and out-of-band changes

> Ingrest docs. Online: https://ingrest.com/docs/security/audit/

## Audit

**Audit** records every change through the UI, API, MCP and CLI: who, from where, what and with which result.
MCP calls also record the tool name. Passwords, tokens, keys and credentials in URLs are masked.

Each entry stores the hash of the previous one. When the page opens, the panel checks the chain and shows whether it is
intact: an entry in the middle of the log cannot be changed or deleted unnoticed. The log can be exported to JSONL or
CSV.

## Out-of-band changes

The panel watches for things changed around it and raises the "Changed outside the panel" alert. For example:

- new accounts with uid 0 or with a shell, SSH keys added by hand;
- a replaced panel or tool binary, or replaced images of service containers;
- web server files or stack compose files edited on disk;
- deleted or changed firewall rules (the panel puts them back itself), an active ufw or firewalld;
- stopped app and PostgreSQL containers, deleted certificates, an empty backup repository;
- a stopped DNS server or Runtime agent.

The alert links to the page where this is fixed and closes itself once the cause is gone.
