# Containers and stacks

> Ingrest docs. Online: https://ingrest.com/docs/apps/containers/

**Containers** shows the containers of every Docker runtime on the server, rootless included. Next to it are **Images**,
**Stacks**, **Networks**, **Volumes** and **Events**.

## Containers

- Start, stop, restart, pause, logs and a terminal inside the container. The terminal needs a fresh confirmation (sudo).
- **Recreate** changes a container's settings; if the new one does not start, the old one comes back.
- On delete, named volumes stay; anonymous ones are removed only if you tick that.
- The panel's own service containers allow only restart and terminal; privileged ones allow only restart.

## Image updates

The **Updates** button sets a rule per container. Registries are checked every 6 hours.

- **When:** notify only (default) or install in the nightly maintenance window.
- **What:** the same tag only (a new digest, default), security fixes only, patch or minor releases. The panel never
  installs a new major version.
- Named volumes are snapshotted before the update.
- After the update the panel waits for the container to become healthy (healthcheck, up to 5 minutes) or to run 10
  seconds without restarts. If it does not, the old container comes back and the failed tag is not tried again in the
  window.

The rule is bound to the container name and survives a recreate.

## Stacks

A stack is a compose project. **New stack** creates one in `/srv/stacks/<name>`; **Import compose** takes an existing
project in its folder and restarts nothing.

- `compose.yml` and `.env` are edited in the panel. **Plan and apply** checks the files and shows the diff without
  changing anything; **Apply** runs `docker compose up -d --remove-orphans`.
- Stack volumes can be snapshotted before an apply.
- **History** keeps past versions of the files. **Down** stops the stack; files and named volumes stay.
- If a panel restart cuts off an apply, services it had already stopped stay stopped until the next **Apply**.

## Docker and rootless

**Settings** has tabs for Docker:

- **Runtimes**: installing and updating Docker Engine. An update restarts every container, so its rule is either notify
  only or install in the window.
- **Users**: rootless Docker for a specific user: its own daemon, with containers shown in the panel as the
  `docker@<user>` runtime.
- **New containers**: defaults for the create form: restart policy `unless-stopped`. A daily prune can be turned on; by
  default it covers dangling images and build cache older than 24 hours. Volumes are never removed automatically.
- **Daemons**: `daemon.json` settings: log rotation (3 files of 10 MB at install), DNS, mirrors, live-restore.
- **Registries**: credentials for private images.
