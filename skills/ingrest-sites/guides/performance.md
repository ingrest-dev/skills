# Speed: what can be tuned and in what order

Suggestions with their trade-offs; the user decides. Panel defaults already suit most servers. Measure, change one
thing, measure again, and undo what did not help.

## 1. Find the slow part

| Question | Where to look |
| --- | --- |
| What does the panel itself suggest for this site? | Site → **Recommendations**, `sites_list_recommendations`: reads 7 days of the site's log, needs at least 500 requests |
| Which sites are slow or busy? | `sites_list_traffic` (requests, 5xx, backend p95 over 24 hours), site **Analytics** |
| Is the cache working, which backend server is slow? | `sites_get_live`: cache hits and misses, server response times |
| Is the server out of CPU, memory or disk speed? | **Metrics**, `metrics_get`; `containers_list` shows the limits of each container |
| Is it the database? | `postgres_list_activity`, `postgres_get_settings`, slow queries (section 6) |

High backend p95 means the app or its database: web server settings will not fix that, a cache can only hide it. A fast
backend with slow pages points at file sizes, compression, browser cache or distance to visitors.

## 2. Static files

The largest gain for a static site or a built frontend usually comes from the first two items.

- **Ready compressed copies.** With **Compression** on, nginx sends `app.js.br`, `app.js.zst` or `app.js.gz` lying next to
  `app.js` as they are. No CPU is spent per request, and the build can use the highest level, which is too slow on the
  fly. The panel does not create these files: the frontend build has to. Only for files nginx serves from disk; a
  frontend inside a container behind a proxy site must do this itself. Add a step after the build, for example:

  ```sh
  find dist -type f \( -name '*.html' -o -name '*.css' -o -name '*.js' -o -name '*.mjs' -o -name '*.json' \
    -o -name '*.svg' -o -name '*.xml' -o -name '*.txt' -o -name '*.wasm' \) -size +1k \
    -exec gzip -9 -k -f {} \; -exec brotli -q 11 -k -f {} \; -exec zstd -19 -q -k -f {} \;
  ```

  Take only the tools the build image has; most bundlers have a compression plugin too. Make the copies on every build:
  nginx does not compare them with the original, so a leftover copy keeps serving the old content. Images, woff2 and
  archives gain nothing.
- **Browser cache** (site **Performance**): HTML **Revalidate (no-cache)**. Only when file names contain a content hash:
  CSS, JS and fonts `1y` plus **Immutable assets**. Without hashes use **Revalidate** or a short term, or visitors keep
  the old `app.css` after a deploy. Immutable covers images and media too, so without hashes in all those
  names visitors keep old files after a deploy. If only one folder is hashed, cache that folder with its own route. On
  proxy sites `Cache-Control` comes from the app: set it there.
- **Compression on the fly** for everything else: levels 4 to 6 for gzip and brotli and 3 for zstd are a good balance.
- **Images**: WebP or AVIF in the right size often saves more than any server setting.
- **HTTP/3 is not a speed button: leave it off unless there is a reason.** It can help clients on mobile and lossy
  networks, a mobile app for example. On fast, stable connections it often gives nothing or is slower than HTTP/2, and
  the web server spends about twice the CPU per request. An older panel may list it under **Recommendations** from the
  number of browser requests alone: that is not a reason to turn it on. To try it, allow QUIC in **Web server →
  Network**, turn it on for one site, open UDP 443 in the provider's firewall too, and compare load times for real
  users and CPU before and after.

## 3. Pages from an app

- **Microcache** (site **Performance → Response cache**, mode **Microcache**): a response lives for 1 second, one
  request refreshes it while the others get the previous copy. It takes traffic spikes off dynamic pages at the price
  of data up to about a second old, or older on a page that is rarely opened. `Cache-Control` or `Expires` from the
  app wins over that second: with `max-age=3600` a page stays cached for an hour, so check the response headers first.
- **By time** with a lifetime for pages that change rarely, with **Serve stale on errors** as a safety net. A
  `Cache-Control` header from the app wins over the lifetime. After a release, purge with
  `sites_purge_cache`; a site in a shared cache zone needs the list of URLs.
- **Check for personal pages before turning any cache on.** The cache key is the scheme, host and address with its
  query. Responses with `Set-Cookie` skip the cache, and so do requests with `Authorization`, except where the panel's own
  password protection is on. A page that changes by a login, cart or language cookie does not: without that cookie in
  **Bypass on cookie** one visitor can get another's page. Safer: cache only public routes with their own **Proxy cache**
  setting. Then turn on the status header (`X-Cache-Status`) and compare a guest with two different signed-in users.
- **Bypass on cookie** takes exact names of letters, digits and `_`. Names such as `connect.sid`, `__Host-session` or
  `next-auth.session-token` are refused: put `Cookie` into **Bypass on header** instead (any request with a cookie then
  skips the cache), or leave the route uncached. Never turn the cache on with the login cookie left out. An app that
  signs users in by another header, such as `X-Api-Key`, needs that header there too.
- The response cache works for proxy routes, not for PHP-FPM routes.
- **Backend connections** are kept open by default for HTTP; for PHP-FPM they are reused only when keepalive is set on
  the upstream, and then it should stay below the FPM pool size divided by the number of nginx workers. With several
  backend servers, `ewma` or `least_conn` balancing sends less to the slow one.
- Turn response buffering off only for streaming (SSE, live output): with it on, a slow client does not hold the app.

## 4. Logs and the disk

- **Log buffer** (**Web server → Performance**): 1 s by default. 5 s or 60 s write to disk less often, which matters on
  slow disks and high traffic. Analytics, Shield autoban and the **Logs** page see requests that much later, so 60 s also
  delays bans.
- **Skip successful static files** (site **Logs**): much smaller logs on sites with many assets. Errors and Shield blocks
  are still logged and analytics still counts the requests, but the 5xx share, slow response alerts, the cache hit ratio
  and the panel's advice on assets then see only the logged part. Read the recommendations first, then turn it on.
- Avoid **No access log** for speed: the site drops out of analytics, Shield autoban and **Logs**.

## 5. Web server as a whole

**Web server → Performance**, `webserver_get_tuning`. Workers per CPU core, sendfile and a socket per worker are already
on.

- **open_file_cache** (0, off, by default): keeps file descriptors and metadata, useful with many small files under
  steady load or a slow disk. A few thousand entries, about the number of files requested regularly, is a reasonable
  start. Lookups, failed ones too, are remembered for up to 60 seconds: files replaced in place can be served old, and
  a file that was just added can answer 404, for up to a minute.
- **worker_connections**: raise only when the error log says they are not enough, and keep the open file limit at
  least twice as high.
- A shared **cache zone** (**Web server → Cache**) puts several sites under one disk limit; it is not faster by itself.

## 6. PostgreSQL

- **Queries first.** A missing index costs more than any setting. Panel instances load `pg_stat_statements`: in a
  database with the extension, sort by `total_exec_time` and take the top few with `postgres_query`. If the text of
  other roles' queries is hidden there, the user can run the same query as the instance superuser. Then `EXPLAIN` them
  with real values in place of `$1` (or `EXPLAIN (GENERIC_PLAN)` on PostgreSQL 16 and newer) and propose an index. A
  plain `CREATE INDEX` blocks writes to the table while it builds: on a live table use `CREATE INDEX CONCURRENTLY` as
  the only statement in the call. `postgres_execute` stops after `timeout` (60 seconds by default, 300 at most), so
  build an index on a large table with `psql`. A build that was cut off leaves an invalid index: drop it before trying
  again.
- **Server settings → Performance** (`postgres_get_settings`) recommends values for an SSD and a web workload. For
  panel instances they are counted **from all the memory of the server**: with apps or a second instance next to it,
  take a smaller share, or the server runs into swap. The recommended `max_wal_size` can take several GB of disk. Some
  values, such as `shared_buffers`, need a restart.
- **Pooler** when many short connections take the memory; see the limits of transaction mode in the skill.

## 7. Server and containers

- **Settings → Host tuning** (`host_get_tuning`), each switch can be undone: **BBR** for lossy links, **No slow start
  after idle**, **Swap as a reserve**, **Connection table size** for bursts of connections, **UDP buffers** only if
  HTTP/3 is in use. Not available inside a container such as LXC.
- **Memory and CPU limits** on side containers protect the database and the main app from them. Too low a limit makes
  things worse: the container is killed out of memory or throttled.
- **Builds** in **Deploy** compete with live traffic: set a memory limit for the build or build the image elsewhere.
- The alerts **Slow responses (p95)** and **Out of memory (OOM)** tell when it gets slow again.

## A short order for most servers

1. Go through **Recommendations** for the busiest site and apply what fits.
2. Ready compressed copies and browser cache for the frontend.
3. The slowest queries, then PostgreSQL settings for the memory it may really use.
4. Microcache or a cache by time on public pages.
5. Log buffer, static requests out of the log, host tuning.
