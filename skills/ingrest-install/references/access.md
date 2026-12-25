# Panel access

> Ingrest docs. Online: https://ingrest.com/docs/start/access/

## Address

The panel listens on its own random port and answers only on a secret path, for example
`https://203.0.113.10:34817/k3Xq9vB2LmP0aZ7w`. Without the path the port answers nothing. If the address leaks, change
the path in **Settings → Panel access**; the password and the second factor are still required.

The same section has:

- **Domain.** The panel port answers on the domain with its certificate. Passkeys need a domain.
- **Also through the web server on port 443.** The panel opens at `https://domain` without a port.
- **Only through the web server.** The panel port is closed to everyone. The panel then depends on the web server.
- **Interfaces and IP versions.** For example, only a private network or a VPN.
- **Who reaches the panel.** IPs, networks, countries or AS numbers. Set on the panel row in the firewall; it applies
  even when the firewall is off.

Closing the port, or an interface change that would cut off this browser, waits 3 minutes for a confirmation from the
new address; otherwise nothing changes. A port change applies at once: the panel restarts on the new port.

**Public address** is a second random port for webhooks, MCP clients and API tokens; it is on right after the install.
The main port then serves only the panel in the browser. If your provider has an external firewall, open this port too,
or git provider webhooks will not arrive.

## A server behind NAT

Some providers do not assign the public IP to the server itself: its network interface has only a private address, for
example `192.168.0.10`. The dashboard then offers **Set external address**. Enter the public IPv4 from your provider's
control panel. If the panel has already filled one in, it is a guess: check it. You can change the address later in
**Settings → System**.

The external address is used in panel links, in `sudo ingrest url`, in the address other servers connect to and in the
DNS check of sites. It does not change ports or firewall rules: if your provider has its own firewall, open the ports
there yourself.

If the server is reached only from the local network, choose **There is none**. After a move to another machine or a
change of the private address, the panel stops using the old external address and asks again.

## Sign-in

- The password is at least 12 characters.
- Second factor: a TOTP app with recovery codes, or passkeys. Passkeys work only on the panel domain with an issued
  certificate, not on an IP. While the certificate is valid, the password alone is not enough to sign in or confirm
  actions; without a valid certificate, sign-in falls back to the password and the panel raises an alert.
- A browser marked as trusted signs in without TOTP for 30 days.
- After 5 failed attempts from one IP, sign-in from it is blocked, first for a minute, then longer, up to an hour. After
  20 failed attempts the account is locked for a while for everyone except trusted browsers.

## Sessions and sudo mode

A session ends 12 hours after sign-in or after 30 minutes of inactivity. Dangerous actions ask you to confirm the second
factor (or the password if there is no second factor); after that, sudo mode lasts 15 minutes. The limits are in
**Settings → Sessions**, which also lists active sessions and ends them.

## If access is lost

Run these on the server over SSH:

| Command                           | When                                                                    |
| --------------------------------- | ----------------------------------------------------------------------- |
| `sudo ingrest url`                | You forgot the panel address.                                           |
| `sudo ingrest reset-password`     | You forgot the password: sets a new random one and ends all sessions.   |
| `sudo ingrest reset-2fa`          | You lost TOTP and the recovery codes: removes the second factor and sessions. |
| `sudo ingrest panel listen-reset` | The panel does not open after an interface change or closing the port.  |
| `sudo ingrest firewall reset`     | The firewall cut you off: turns it off and resets "Who reaches the panel". Rules are kept; the panel restarts on its own. |
| `sudo ingrest tls renew`          | The panel's own self-signed certificate expired.                        |

Resetting the password or the second factor does not revoke API tokens and MCP connections: the command shows how
many are still valid. If someone else may have had access, revoke the ones you do not know on the **Tokens** page.
