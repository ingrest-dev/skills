# First steps

> Ingrest docs. Online: https://ingrest.com/docs/start/first-steps/

Once the administrator exists the panel works, but part of the protection is yours to turn on. Go through these steps in
order.

1. **Protect the sign-in.** In **Settings → Security**, turn on a TOTP app and save the recovery codes. If the panel will
   have a domain, add a passkey. See [Panel access](access.md).

2. **Give the panel a domain.** In **Settings → Panel access**, set a domain and issue a certificate. Without a domain
   the browser warns about the self-signed certificate, and passkeys do not work.

3. **Set up notifications.** In **Alerts**, add a channel such as email, Telegram, Slack or a webhook. Without a channel,
   incidents show only in the panel.

4. **Pick a scan engine.** In **Vulnerabilities**, choose Trivy or OSV. Until an engine is chosen, nothing is scanned.
   See [Vulnerabilities](https://ingrest.com/docs/security/vulnerabilities/).

5. **Decide what updates on its own.** By default the panel only reports new versions. Per-area rules are set in
   **Updates**, see [Updates](https://ingrest.com/docs/security/updates/).

6. **Turn on backups.** In **Backups**, create a storage, ideally off this server, and a set: what to copy and on which
   schedule. By default nothing is backed up.

7. **Add a site.** In **Sites**, click **Add site**, point the domain at the server and issue a certificate.

The firewall is off by default. Turn off ufw before you turn it on. Every firewall change has to be confirmed within 60
seconds or it rolls back, and if a rule change cuts your address off from the panel, it warns you before it applies. If you
still lose access, `sudo ingrest firewall reset` helps.
