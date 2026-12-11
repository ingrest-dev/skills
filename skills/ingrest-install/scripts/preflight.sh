#!/bin/sh

say() { printf '%s: %s\n' "$1" "$2"; }

os="$([ -r /etc/os-release ] && (. /etc/os-release && echo "$ID:$VERSION_ID"))"
case "$os" in
debian:12 | debian:13 | ubuntu:24.04 | ubuntu:26.04) say os "$os (supported)" ;;
*) say os "${os:-unknown} (NOT supported: Debian 12, 13, Ubuntu 24.04, 26.04)" ;;
esac

case "$(uname -m)" in
x86_64 | amd64) say arch "amd64 (supported)" ;;
aarch64 | arm64) say arch "arm64 (supported)" ;;
*) say arch "$(uname -m) (NOT supported)" ;;
esac

root=no
[ "$(id -u)" -eq 0 ] && root=yes
say root "$([ "$root" = yes ] && echo yes || echo "no (run as root or through sudo; firewall and port owners are unknown)")"
say systemd "$(command -v systemctl >/dev/null 2>&1 && echo yes || echo "MISSING (required)")"
virt="$(systemd-detect-virt -c 2>/dev/null || true)"
say container "${virt:-none}"

if [ -x /opt/ingrest/bin/ingrest ]; then
	say ingrest "installed, $(/opt/ingrest/bin/ingrest version 2>/dev/null | head -n 1), service $(systemctl is-active ingrest 2>/dev/null || echo unknown)"
else
	say ingrest "not installed"
fi

if command -v docker >/dev/null 2>&1; then
	pkg="$(dpkg-query -W -f='${db:Status-Abbrev} ${Package}\n' docker-ce docker.io 2>/dev/null | awk '$1 == "ii" {print $2}' | tr '\n' ' ')"
	case "$pkg" in
	*docker-ce*) src="official docker-ce" ;;
	*docker.io*) src="distro package docker.io" ;;
	*) src="unknown source" ;;
	esac
	say docker "$(docker version --format '{{.Server.Version}}' 2>/dev/null || { [ "$root" = yes ] && echo 'daemon not reachable' || echo 'daemon unknown (needs root)'; }), $src"
	say docker_compose "$(docker compose version --short 2>/dev/null || echo missing)"
else
	say docker "not installed (the installer adds it from get.docker.com)"
fi

say curl "$(command -v curl >/dev/null 2>&1 && echo yes || echo "MISSING (apt-get install curl)")"
if command -v openssl >/dev/null 2>&1; then
	say openssl "$(openssl version 2>/dev/null)"
else
	say openssl "MISSING (needed for the signature check: apt-get install openssl)"
fi

fw=""
[ "$root" = yes ] || fw="ufw unknown (needs root);"
[ "$root" = yes ] && command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -q "Status: active" && fw="ufw"
systemctl is-active firewalld >/dev/null 2>&1 && fw="${fw:+$fw }firewalld"
say host_firewall "${fw:-none active}"

panels=""
for p in /usr/local/cpanel:cPanel /usr/local/psa:Plesk /www/server/panel:aaPanel /usr/local/hestia:HestiaCP \
	/usr/local/vesta:VestaCP /home/clp:CloudPanel /usr/local/CyberCP:CyberPanel /opt/1panel:1Panel \
	/data/coolify:Coolify /etc/dokploy:Dokploy /etc/webmin:Webmin /usr/local/mgr5:ispmanager; do
	[ -e "${p%%:*}" ] && panels="${panels:+$panels, }${p#*:}"
done
say other_panels "${panels:-none found}"

if command -v ss >/dev/null 2>&1; then
	flags=-Hltn
	[ "$root" = yes ] && flags=-Hltnp
	busy="$(ss "$flags" 'sport = :80 or sport = :443' 2>/dev/null | awk '{print $4, $6}' | sort -u | tr '\n' ';')"
	say ports_80_443 "${busy:-free}"
fi

say memory_mb "$(awk '/^MemTotal:/ {print int($2 / 1024)}' /proc/meminfo)"
for d in / /opt /var/lib; do
	[ -d "$d" ] && say "disk_free_$d" "$(df -Pm "$d" | awk 'NR == 2 {print $4 " MB on " $6}')"
done

pending=no
[ -e /var/run/reboot-required ] && pending=yes
say reboot_pending "$pending"
