# PostgreSQL

> Ingrest docs. Online: https://ingrest.com/docs/apps/postgresql/

**Databases** runs PostgreSQL in panel containers and connects external servers.

## Instances

- **New instance**: an `ingrest-pg-<name>` container with a volume and a network of the same name for apps. The port is
  published only on 127.0.0.1. The superuser password is generated and stored encrypted.
- **Connect server**: an external PostgreSQL; the connection is checked before saving.
- The panel installs PostgreSQL 18 and 19; new instances get 19 by default. Instances on older versions work but get no
  new releases: upgrade them with a major upgrade.

## Databases and roles

- A new database without an owner gets a role of the same name; the password can be shown again with a confirmation (sudo).
- A read-only role sees existing and future tables of the `public` schema.
- **Extensions** are installed by the panel's role (the superuser in panel containers, the connection's role on an
  external server): into the first schema of the `search_path` that a superuser owns, else into `public`.
- On a password change, linked apps from Deploy and Library get the new password at once and restart.
- **Server access**: by password from any address (like the official image), only from the instance network and the
  server itself, or each role only to the database of its own name. A setting that would cut off the panel rolls back.
- **Server settings** suggests values by memory size. Editing all of `postgresql.conf` needs a confirmation (sudo).

## Dumps

A dump in custom (default) or plain format; dumps can be downloaded. A restore into an existing database goes through a
temporary database and replaces it only on success, and a safety dump is taken first. Safety dumps are kept 30 days.

## Point-in-time recovery (PITR)

The **PITR** tab turns on WAL archiving and base backups through WAL-G into a storage from **Backups**. By default a
base backup runs daily and 7 are kept. Turning it on may recreate the container. You can restore into a new instance or
in place; an in-place restore keeps the old data in a separate volume.

## Pooler

PgBouncer on port 6432 in the instance network, in transaction mode by default. Each app decides whether to connect
through it. Turning the pooler off disconnects the apps that use it.

## Replication

A replica on another server managed by the panel: a separate port with TLS 1.3, opened in the firewall only for
replicas. It needs the firewall with container filtering and server access other than "from any address"; turning it on
briefly restarts the container. A replica can be promoted to primary: the panel stops and isolates the old primary.

## Updates

- **Minor** updates recreate the container on the same volume with a short downtime. They install automatically in the
  maintenance window if the update policy allows it, or by hand at any time.
- **Major upgrade** first checks the size, free space and extensions, then runs `pg_upgrade`. The old data stays in a
  separate volume until you confirm the result or roll back.
- A replica or an instance with replicas cannot take a major upgrade: remove the replicas and add them again after it.
- After an upgrade to 19 the panel rebuilds full text search and pg_trgm indexes; until then, searches through them can
  be inexact.

There is no SQL console in the panel: run queries through the API or MCP.
