# Sites and web server

> Ingrest docs. Online: https://ingrest.com/docs/sites/sites/

Sites are served by nginx in the `ingrest-edge` container. It runs independently of the panel: while the panel is
stopped, sites keep opening, but certificates are not renewed, autoban does not work and Shield attack mode does not turn
itself off until the panel is back.

## New site

In **Sites**, click **Add site**. The wizard has four steps: domain, source, protection, review. Until a certificate is
issued, the site works over HTTP.

| Type          | What it does                                                                     |
| ------------- | -------------------------------------------------------------------------------- |
| Reverse proxy | Proxies to a container or a server by address, except link-local addresses and the panel port. |
| Static files  | Serves files from the `public` folder. Has an SPA mode and directory listing. Never serves PHP source: `.php`, `.php7` and the like, `.phtml`, `.phar`, `.phps` answer 404 (SPA mode returns the app page). |
| Redirect      | Sends every request to another address, with code 301 by default.                |
| TCP/UDP stream | Forwards a port, or TLS by SNI on 443. Shield, WAF and analytics do not apply. |

A PHP app (Laravel, Symfony, WordPress) is a **Static files** site: in the wizard pick **Unknown paths → /index.php**, and it
adds a PHP-FPM route for `\.php$` to the given address. nginx serves the files of the site folder itself and passes PHP to
PHP-FPM, so the site folder holds the public folder of the app, `index.php` included, and the script root points at the same
files inside the container. This replaces a hand-written `location /` with `try_files` in **Own directives**, which gets
none of the PHP guards.

## Site settings

- **Domains & network.** The first domain is the primary one; extra domains are served by the same site and go into the
  certificate. **Canonical name** sends the other names to one domain with code 301.
- **Routes.** Single paths can go to another proxy, to PHP-FPM, or be closed with their own IP and password rules (site
  users). The rules of such a **protected path** also cover regex routes and regex blocks of own directives that match under
  it, unless they set access rules of their own. A PHP-FPM route answers 404 to PHP files in upload, cache and library folders (`uploads/`, `upload/`,
  `images/`, `img/`, `tmp/`, `logs/`, `storage/`, `vendor/`, `wp-content/cache/`, `wp-content/upgrade/`, `sites/*/files/`, `/media/` and more), so a
  script dropped there does not run. To run PHP from such a folder, add your own `location ^~ /path/` block with a nested
  PHP location in **Own directives**. For everything else there are **Own directives**. A confirmation (sudo) is needed for own directives, edits on
  the **Config** tab, listen addresses, new or retargeted streams, sites on the panel domain and restoring a version from
  **History**.
- **Performance.** Response cache (including a 1-second microcache), browser cache, gzip, brotli and zstd compression.
- **Access.** IP rules are checked in order; an address that matches no rule is let through. You can add a password
  (basic auth) and require both conditions or either one.
- **Headers.** Ready-made security headers: nosniff, X-Frame-Options, Referrer-Policy, Permissions-Policy, CSP. New
  static and proxy sites send the first three; if the backend sends one itself, its value stays (except CSP).
- **Maintenance mode** answers every request with code 503 and a stub page.

If you turn off a site's access log, the site also drops out of analytics, Shield autoban and **Logs**.
**Skip successful static files** shortens the log while the site stays in analytics.

## Web server

Shared nginx settings are in **Web server**: performance, cache, hidden files, modules, stub pages, config files and
history. The ModSecurity module for WAF is off by default and is turned on in the **Modules and image** tab.

In **Hidden files** every group is on by default except **Source maps** and **README and licenses**. A file that answers
404 although it exists may be on this list: configs such as `*.conf` or `*.ini`, lock files, logs, backups and shop
downloads are hidden too.

**History** keeps config versions, and any of them can be restored.

## Limits

- Config files on disk are rewritten on every apply. Edit them in the panel: in the site's **Config** tab or in **Web
  server → Config files**. Most edits are read back into the form. Maintenance mode, canonical name, browser cache, basic
  auth users, the certificate, Shield and WAF lines and hidden file exceptions are set only in the form. While
  maintenance mode is on, only domains, access and logs are read back; a fully custom config is not read into the form.
- Protective lines (hidden files, bans, protected path access, the PHP source and upload guards) are added to site files by the panel update itself. Other
  generator changes wait for you: the **Config** tab shows **Panel update for this file**; review and apply it (the fix
  for PHP stalls under load arrives this way). Own directives get neither PHP guard.
