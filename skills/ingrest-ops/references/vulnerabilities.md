# Vulnerabilities

> Ingrest docs. Online: https://ingrest.com/docs/security/vulnerabilities/

**Vulnerabilities** looks for known vulnerabilities in what runs on the server and puts the most dangerous ones on top.

## Engine

Until an engine is chosen, nothing is downloaded or scanned. The choice is in **Vulnerabilities → Settings**.

- **Trivy** (recommended) keeps the vulnerability database on the server: about 1.9 GB on disk including Trivy itself,
  and up to 200 MB of memory during a scan.
- **OSV.dev API** keeps no database but sends the names and versions of app packages and the server IP to api.osv.dev.
  It checks only app packages in containers. The Trivy binary (about 180 MB) is still downloaded to list the packages.

With Trivy, an extra OSV lookup is on by default; you can turn it off or exclude your own packages by pattern.

The scanner can be turned off (**Turn off**), and **Delete scanner data** removes findings, ignores, response history,
the vulnerability database and the Trivy image; policies stay.

## What is scanned

- Running containers and site folders (dependencies from lock files).
- Unused images, if turned on; their findings are informational only.
- Server packages and the kernel, if turned on; only critical and high, and only notifications.

New data is checked every hour, and everything is rescanned once a day.

## Signals

- **KEV**: the vulnerability is already exploited (the CISA catalog is downloaded, nothing is sent).
- **EPSS**: the probability of exploitation; the CVE IDs found are sent to api.first.org.
- **Internet-facing**: a public site, host networking or a port published beyond localhost.

KEV and EPSS are on by default.

The list starts with exploited advisories (KEV) and those fixable in running code.

## Response

- **Policies** decide what to do with a finding: notify, quarantine the site or stop it. The first matching policy wins.
- By default the policy for high severity with signs of exploitation is on, and it only notifies. A policy that
  quarantines exploited critical vulnerabilities exists but is off.
- At most 3 sites go into quarantine per check; stopped containers do not start again on their own.
- An ignore hides a finding (the **Ignored** tab): a reason is required, an expiry is optional.
- **Pre-start check** scans an image before a deploy: off by default, it can warn or block.
