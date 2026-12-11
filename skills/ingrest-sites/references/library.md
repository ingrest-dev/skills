# App library

> Ingrest docs. Online: https://ingrest.com/docs/apps/library/

**Library** installs ready apps: a stack, a database, a site with a certificate, a Shield mode and backups in one
action. Images of the built-in catalog and git catalogs are pinned by digest.

## Install

Before installing, the panel shows the plan: the steps, the compose file and `.env` with secrets hidden. If the install
fails halfway, what was created is removed.

- With a domain, a site is created and a certificate issued; without one, the app is reachable only on 127.0.0.1.
- If you pick a storage, a daily backup of the app's volumes and database is added.
- **Connect through the pooler**: if the PostgreSQL instance has PgBouncer on.

## Update and remove

**Update** shows the stack diff, runs the app's hooks and, if you want, a backup first; if the apply fails, the previous
files come back. **Roll back** returns the previous version.

On removal the site and the stack are deleted; volumes, the database with its role and the backup set only if you tick
them.

## Your own catalogs and apps

- **Catalogs** are public git repositories with a signed `index.json`. The panel syncs them every 6 hours and checks the
  signature and checksum of every app. If a sync fails, the previous list stays.
- **Import compose / Dokploy** turns a compose file or a Dokploy template into a library app: the web service is
  published on 127.0.0.1, host paths become volumes, variables become parameters.
