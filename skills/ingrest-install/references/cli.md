# CLI

> Ingrest docs. Online: https://ingrest.com/docs/reference/cli/

Every command runs as root on the server. `ingrest <command> -h` shows the flags.

## Access and sign-in recovery

| Command                      | What it does                                                                      |
| ---------------------------- | --------------------------------------------------------------------------------- |
| `ingrest url`                | Prints the panel addresses.                                                       |
| `ingrest setup-token`        | While there is no administrator: issues a new 24-hour link, the old one stops working. |
| `ingrest reset-password`     | Sets a new random administrator password and ends all sessions; API tokens and MCP connections stay. |
| `ingrest reset-2fa`          | Removes the administrator's TOTP, passkeys, recovery codes and sessions.          |
| `ingrest panel listen-reset` | Opens the panel port on all interfaces and IP versions again.                     |
| `ingrest firewall reset`     | Turns off the firewall, resets the panel sources and restarts the panel; rules are kept. |
| `ingrest tls renew`          | Replaces the panel's own self-signed certificate with a new one.                  |

## Backups and rollback

| Command            | What it does                                                                                       |
| ------------------ | -------------------------------------------------------------------------------------------------- |
| `ingrest backup`   | Saves the config, keys, TLS files and a panel database snapshot to a tar.gz.                       |
| `ingrest restore`  | Restores the panel from a restic repository (`--repo`) or an archive set (`--archive`); the ingrest service must be stopped. |
| `ingrest rollback` | Restores the panel binary and database saved before the last update.                               |

## Service and server

| Command                          | What it does                                                              |
| -------------------------------- | ------------------------------------------------------------------------- |
| `ingrest doctor`                 | Checks the config, keys, database, service and server requirements; warns about test settings `dev.*`. |
| `ingrest service install`        | Installs, enables and starts the systemd unit.                            |
| `ingrest service uninstall`      | Stops and removes the systemd unit.                                       |
| `ingrest uninstall`              | Removes the panel; without `--yes` it only prints the plan. See [Install](install.md). |
| `ingrest runtime install docker` | Installs or updates Docker.                                               |
| `ingrest node join <code>`       | Connects the server to a controller, see [Multiple servers](https://ingrest.com/docs/server/nodes/). |
| `ingrest mcp`                    | Serves MCP over stdio and forwards calls to the running panel.            |
| `ingrest openapi`                | Prints the OpenAPI document.                                              |
| `ingrest version`                | Prints the version.                                                       |
