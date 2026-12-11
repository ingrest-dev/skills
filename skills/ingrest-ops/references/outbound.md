# Outbound traffic and DNS

> Ingrest docs. Online: https://ingrest.com/docs/security/outbound/

A compromised app usually connects somewhere: for commands, to download tools or to send data out. **Outbound traffic**
shows where each container connects and lets you allow only what is needed.

## DNS

**DNS** turns on the panel's DNS server for the server and containers.

- Upstreams: up to 8, plain addresses or DoT, DoH, DoQ. When turned on, the server's current resolvers are taken.
- The cache is on. If upstreams are down, cached answers are served for up to 24 more hours.
- Single domains can be sent to your own servers.
- A log of recent queries can be turned on; it is kept only in memory.

Turning it on needs a Docker restart (with live-restore, containers keep running) and container restarts. The plan
before turning it on shows what exactly restarts.

## Name rules

A name can be blocked or answered with an address for one container or for all; `*.example.com` includes subdomains. A
dry run shows which names from the last 7 days the rule would match. Rules do not affect connections by IP without DNS.

## Connections

- Connections are visible only when [Runtime](runtime.md) is on, and only TCP.
- For the first 7 days new destinations raise no alerts: the panel learns the normal behaviour.
- A container **Allowlist** works in **Report** mode (reports violations) or **Enforce**. Enforce needs both DNS and
  connections, and the container has to be restarted after DNS is turned on. Only for containers on the root Docker
  daemon.
