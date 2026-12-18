# Updates

> Ingrest docs. Online: https://ingrest.com/docs/security/updates/

**Updates** shows everything the panel can update and the history of installed, failed and rolled-back updates. Rules
are set in the section settings, **Policy** tab.

## Areas

| Area              | What it covers                                                              |
| ----------------- | --------------------------------------------------------------------------- |
| Panel             | The panel itself.                                                           |
| Panel containers  | Web server, PostgreSQL, PgBouncer, Tetragon, Trivy, BuildKit, Railpack.     |
| Host tools        | restic, rclone, wal-g.                                                      |
| OS packages       | unattended-upgrades: security only, distribution updates or everything.     |
| Docker Engine     | Notify or window only: an update restarts every container.                  |

For each area you choose which versions to install ("Security only", "Patch releases", "Minor releases" or "All,
including major") and when: notify only, in the window, or as soon as found. Releases with security fixes install at any
level unless they change the major version; majors install only at "All, including major". PostgreSQL and PgBouncer install in the
window even when set to "as soon as found". Your containers update by their own rules, see
[Containers and stacks](https://ingrest.com/docs/apps/containers/).

## Defaults

- Notify only everywhere: nothing updates until you allow it.
- The maintenance window is daily from 04:00, one hour. Order: panel containers and host tools, PostgreSQL, PgBouncer,
  your containers, web server, Docker, OS, panel.
- A reboot at the end of the window, when OS packages need one, is off; you can turn it on.

## OS packages

The panel configures unattended-upgrades. On save it checks with a dry run that no other apt config overrides the
settings. Docker packages are excluded from automatic updates. Packages are not rolled back.

## Panel

- Releases are signed; the panel checks the signature, starts the new version on trial and saves the current binary and
  a database snapshot.
- If the new version does not run normally within 10 minutes, the old one comes back. A rolled-back version is not
  installed automatically again.
- Before the restart the update waits for running jobs to finish.
- To go back to the previous version by hand: **Roll back** or `sudo ingrest rollback`. Changes made after the update
  are lost.
- The release channel (Stable or Beta, Stable by default) is chosen in the settings, **Panel** tab. It also applies to
  panel containers and host tools.

The web server and components (panel containers and host tools) roll back with **Roll back** too; automatic updates then skip that
version.

A web server too old for the new panel is updated along with it, even when the policy only notifies.
