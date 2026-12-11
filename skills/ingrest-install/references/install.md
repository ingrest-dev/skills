# Install

> Ingrest docs. Online: https://ingrest.com/docs/start/install/

## Requirements

- Debian 12 or 13, Ubuntu 24.04 or 26.04, amd64 or arm64.
- systemd and root access.

## Install

1. Run the installer as root:

   ```sh
   curl -fsSL https://github.com/ingrest-dev/ingrest/releases/latest/download/install.sh | sudo sh
   ```

2. At the end the installer prints one-time links for creating the administrator. They are valid for 24 hours. Open one
   of them in a browser.

3. The browser warns about a self-signed certificate. Compare its SHA-256 fingerprint with the one the installer printed
   and continue.

4. Set the administrator name and password (at least 12 characters).

The panel port is picked at random from 20000–60000. If your provider has an external firewall, open the port from the
link there.

If the link is lost or expired, `sudo ingrest setup-token` issues a new one and the old one stops working. After the
setup, `sudo ingrest url` prints the panel addresses.

An AI agent can run the install for you: the [agent skills](https://ingrest.com/docs/server/api/#agent-skills) check the release
signature before they run the installer.

## What the installer changes

- Upgrades system packages (`apt-get full-upgrade`) on a first install only: if Ingrest is already installed, packages
  stay as they are. Waits for another apt run (apt-daily, unattended-upgrades) to finish. Warns if a reboot is pending.
- Downloads the binary from GitHub, checks the release signature (minisign; needs OpenSSL 3, installs it if missing) and verifies the binary against
  `checksums.txt`. The latest version comes from the signed Stable channel manifest.
- Puts the panel in `/opt/ingrest` and links `/usr/local/bin/ingrest`.
- Installs Docker from get.docker.com if it is missing.
- Installs the `ingrest.service` unit.
- Creates the config, keys, a self-signed certificate and the database. The secret panel path is random.
- Does not turn on the firewall. If ufw is active, it warns: ufw has to be off before you turn on the Ingrest firewall.

## Installer options

| Variable                 | Effect                                                   |
| ------------------------ | -------------------------------------------------------- |
| `INGREST_UPGRADE=0`      | Skips the system package upgrade before the install.     |
| `INGREST_UPGRADE=1` | Upgrades system packages on a reinstall too. |
| `INGREST_UNSIGNED=1` | Skips the release signature check; sha256 sums only. |
| `INGREST_VERSION`        | Installs this version instead of the latest release.     |
| `INGREST_BINARY`         | Installs the binary from a local file, no download.      |
| `INGREST_RUNTIME=none`   | Does not install Docker.                                 |
| `INGREST_UNSUPPORTED_OS` | `1` continues on a system that is not on the list above. |

> **Tip:** Pass the variables to `sh`, not to `curl`: `curl … | sudo INGREST_UPGRADE=0 sh`.

## Uninstall

```sh
sudo ingrest uninstall
```

Without `--yes` the command only prints the plan. The panel is removed; site files, containers, databases and backups
stay.

- The web server is removed with the panel, and sites stop opening. `--keep-web` keeps it running with the current
  config.
- The panel config and database stay, and `sudo ingrest service install` brings the panel back. `--purge` removes them
  too, along with the web server files and the binary. Before that, a panel archive and `keys.txt` with the backup and
  PostgreSQL passwords are saved to `/root/ingrest-<time>/`; `--save-to` picks another place.
- The command refuses to run while DNS or connection control (Outbound traffic) or point-in-time recovery of any database
  (Databases) is on. Turn them off first.
