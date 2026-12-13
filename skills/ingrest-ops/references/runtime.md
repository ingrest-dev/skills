# Runtime

> Ingrest docs. Online: https://ingrest.com/docs/security/runtime/

**Runtime** watches what happens on the server while it runs: which processes start and which files change. It only
reports and blocks nothing. The agent also records outbound connections for
[Outbound traffic](outbound.md).

## Turn it on

**Turn on** installs the `ingrest-tetragon` container: an image of about 100 MB to download and 430 MB on disk, up to
400 MB of memory. It needs amd64 or arm64, a server that is not inside a container, a kernel with BTF
(`/sys/kernel/btf/vmlinux`), cgroup v2 and Docker.

## Rules

On by default:

- **Shell from a web server**: a sign of a web shell.
- **Code file written**: app code changed on the fly.
- **System file changed**: an attempt to persist on the host.
- **Code loaded into the kernel**: a kernel module load.

Noisy, on request: **Shell from an app** and **Shell from a host service**.

You can add your own rules: program starts or file writes by path. Unwanted hits are removed with an ignore by rule,
container, program or path. File writes of BuildKit build steps raise no findings, and their shells do not trip the built-in shell rule. Findings are kept 30 days.
