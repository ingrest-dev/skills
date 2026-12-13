# Alerts

> Ingrest docs. Online: https://ingrest.com/docs/data/alerts/

**Alerts** checks rules every 30 seconds and opens incidents. Without a channel, incidents show only in the panel.

## Rules

A few dozen rules come built in: CPU or memory above 90% for five minutes, a disk 85% full, a container restarted 3
times in 10 minutes, a certificate expiring in 14 days, a backup older than 26 hours, a node down for 5 minutes, changes
outside the panel, a panel sign-in, **Token from a new network**, **Test settings on** (`dev.*` in the panel config) and others. Off by default: "Site down", "Traffic from a new country", "Autoban spike",
"Connection without DNS" and "Host service failed".

Channels can be added to or removed from several selected rules at once.

## Incidents

An incident can be acknowledged or muted. Resolved incidents are kept 30 days.

## Channels

The **Channels** tab adds Telegram, Slack, Discord, Matrix, Microsoft Teams, ntfy, Gotify, email (SMTP), PagerDuty,
Opsgenie and other Shoutrrr services, plus a webhook to your own address.

## Settings

- **Repeat notifications**: every 60 minutes until the incident is acknowledged.
- **Notify on resolve**: on.
- **Quiet hours**: off. When on (23:00–08:00 by default), warnings collect into one digest and critical alerts go out at
  once.
- **Notification language**: English or Russian.
- **Explain new incidents**: a short explanation from AI; needs an AI connection. Off by default.
