# Maintenance

> Ingrest docs. Online: https://ingrest.com/docs/server/maintenance/

## Disk

**Disk** shows partitions with a fill forecast and what takes the space. Cleanup with a preview: old nginx logs,
container logs without rotation, the systemd journal, dangling images, build cache, stopped containers, terminal
recordings older than 30 days, the file trash, the apt cache. To clean up on a schedule, create a "Cleanup" cron job.

## Swap and tuning

**Settings → Swap** creates a swap file; it does not work on ZFS or inside a container. **Host tuning** turns on BBR,
swappiness 10, MTU probing and other kernel settings; turning it off restores the previous value.

## Cron

**Cron** runs commands on the host or in a container, HTTP requests, backups, cleanup, reboots and AI reports. Defaults:
a 10-minute timeout, the next run is skipped while the previous one is going, host commands run as root. Before a
reboot, alert channels get a warning 15 minutes ahead. The panel's own background jobs show here too.

## Processes

**Processes** keeps long-running commands as systemd services `ingrest-proc-<name>`: restart 5 seconds after any stop
(you can pick "On failure"), optionally with memory and CPU limits.

## Files

A file manager with an editor, search, and zip, tar.gz and tar.zst archives. Deleted files go to the trash for 7 days.

## Terminal

A root shell is off by default: the terminal opens as **terminal users**, who can be given sudo. Sessions are recorded,
and recordings are kept 90 days.

## Jobs

**Jobs** shows long operations (deploys, backups, certificate issuance) with progress, author and a cancel button.
