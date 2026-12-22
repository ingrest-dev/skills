# Protection: what is possible and in what order

Suggestions with their trade-offs; the user decides how far to go. A small private server does not need every layer.
Turn on one layer at a time, check that the sites and the panel still open, then go on.

## 1. Read the current state

`panel_doctor`, `report_get`, `alerts_get` (open incidents and changes made outside the panel), `firewall_get` and
`firewall_get_exposure` (what listens and who can reach it), `ssh_get`, `fail2ban_get`, `shield_get`,
`updates_get_policy`, `vulns_get_summary`, `guard_get`, `backups_get`. Without MCP: the same pages of the panel.

Already on after the install: the secret panel path, sign-in lockout, the list of **Hidden files** (`.env`, `.git`,
keys, dumps), three security headers on new sites, kernel rules for the web server where AppArmor is available, and no
answer to requests by IP or for an unknown domain. **Off** until someone turns them on: the firewall, fail2ban, Shield
and the WAF, vulnerability scans, automatic updates by the panel (the OS may run its own), backups, runtime security,
outbound control, alert channels.

## 2. The base for any server

1. **Way back in.** The provider's console works, recovery codes and the address from `sudo ingrest url` are saved.
2. **Panel sign-in**: TOTP with recovery codes; with a domain and a certificate, a passkey. Then limit **who reaches the
   panel** (IPs, a VPN interface, networks). A home address that changes can lock the user out: a VPN or the provider's
   network is safer than one IP.
3. **SSH**: key login checked in a second session, then **Password login** off; **fail2ban**; limit the sources of the SSH
   row in the firewall if the addresses are stable. A different port only makes the logs quieter.
4. **Firewall**. With the default **Accept** policy it closes nothing by itself: either add rules for single ports, or list
   what must stay open and switch to **Drop**.
   - ufw and firewalld have to be off first, and what only they closed is open from that moment. Write down their rules
     and prepare the same ones, then switch over in one go and check `firewall_get_exposure`.
   - **Drop** also cuts containers off from services on the host itself, such as a PostgreSQL an app reaches through
     `172.17.0.1`: add a rule for those ports with the Docker networks as the source.
   - Over MCP the panel does not know the user's own address and cannot warn about a lockout. The change rolls back
     after 60 seconds unless confirmed: have the user ready first, run `firewall_apply`, let them open the panel and a
     new SSH session, and call `firewall_confirm` only after they say both work.

   Databases, queues and admin tools should not be
   published to everyone: check `firewall_get_exposure`, bind container ports to `127.0.0.1` and let a site proxy to
   them. Container filtering must stay on for the rules to cover published Docker ports. The provider's own firewall is a
   good second layer.
5. **Updates**: at least security updates of the OS in the window, see the table in the skill. An unpatched hole is a
   likelier way in than anything below.
6. **Backups** off this server, in protected storage, with a trial restore. This is what helps when the rest failed.
7. **An alert channel** (over MCP set `min_severity`, for example `warning`: by default a new channel gets only the rules
   that name it), and a **vulnerability engine**.

## 3. Public sites

- **Shield**: set the site to **Log**, add presets only for the sites they fit, look at the matches after a few days, then
  switch to **Rules**. Without rules **Log** records nothing. Presets: secret and vulnerability scanners; WordPress probes
  (**not** on WordPress sites); 600 requests a minute per address (shared office or mobile addresses can reach it on busy
  sites, and **Log** does not test this one: compare it with real traffic). Then **Autoban**, which needs the firewall on.
- **Rate limits** on sign-in, password reset, search and other expensive paths do more than one global limit.
- **WAF** (OWASP CRS): **Log**, exclusions for false positives, then **Block**. It costs CPU and care; most useful for
  old or third-party apps that cannot be fixed quickly.
- **Behind a CDN** set **Real client IP**, or bans hit the CDN itself. Visitors can still go around the CDN to the
  server's address: limiting the web server row in the firewall to the CDN's networks closes that, but it applies to
  **every** site on the server, and to the panel too when it opens only through the web server. For HTTP-01
  certificates the panel opens port 80 by itself while they are being checked.
- **Headers**: the Permissions-Policy preset turns off camera, microphone and location, fine for most sites. The
  **Content-Security-Policy** preset is a fixed `default-src 'self'`: it blocks external and inline scripts and
  styles. A site that needs them gets its own header with the allowed sources instead of the preset. Test it on a
  copy. **HSTS** makes browsers insist on HTTPS for two years: turn it on when HTTPS is there to stay. The **Modern**
  TLS profile (TLS 1.3 only) drops old clients.
- **Admin areas** (`/admin`, tools, staging): a **Protected path** with an IP rule or password, or the whole site on a
  private network only.
- **Hidden files**: keep the groups on and add single exceptions per site. Treat source maps as a separate choice: they
  are served by default.
- Country blocks reduce noise, not targeted attacks; make sure the user's own country and services such as webhooks and
  monitoring are not cut off.

## 4. Apps and containers

- Give an app its own database and role, not the superuser. Narrow the instance's **Server access** from "any address".
- **Host access** of a compose app and a mounted Docker socket both mean root on the server for that app.
- Memory, CPU and process limits keep one broken app from taking the server down.
- **Rootless Docker** for apps the user trusts less: a break-out lands in an ordinary user. Some images do not work there,
  and outbound allowlists cover only the root Docker daemon.
- **Pre-start check** scans an image before a deploy: warn first, block later.
- Secrets go into variables marked secret, never into the repository or the image.

## 5. When more is at stake

- **Runtime security** reports shells started by web processes, changed code and system files, and loaded kernel modules.
  It blocks nothing, takes up to 400 MB of memory, and needs a real server or VM, not a container such as LXC.
- **Outbound control** limits what a broken-in app can do next: turn on the panel's **DNS**, then connections (they need
  runtime security), let it learn for a week, set an **Allowlist** in **Report**, and only then **Enforce**. Turning DNS
  on restarts Docker and containers: show the plan first. Payment, mail and update servers are easy to forget.
- **Vulnerability policies** can quarantine a site or stop a container by themselves. Start with notify.
- **Audit** and terminal recordings show who did what. Root on the server can rewrite both, so send alerts elsewhere.

## 6. Agents and integrations

Tokens only for the areas they need, with an expiry and **Works only from**; `sudo` and `mcp:destructive` only on
purpose. **Approval of destructive actions** (**Confirm destructive actions** in older panels) is off by default.
Remove unknown tokens and **OAuth apps**.

## Check the result

- From another network: the sites open, the panel opens only where it should, closed ports do not answer.
  `firewall_trace` shows what the rules do with an address.
- Send a test alert, run a trial restore, open a new SSH session before closing the old one.
- Look again after a month: `report_get`, new exposed ports, ignored vulnerabilities, unused tokens, users and SSH keys.

## What none of this covers

Holes in the app's own code and access rights, a stolen admin session, and large DDoS attacks, which have to be stopped
before the server, by the provider or a CDN. Never promise that a server is "fully protected".
