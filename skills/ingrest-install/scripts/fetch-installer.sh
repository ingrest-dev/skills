#!/bin/sh
set -eu

REPO="ingrest-dev/ingrest"
PUBKEY=RWRjzrUpILsuewiyHaOtSk94R2TK6TLOkvbnmSQVxRaYQhlhztqQq10f
tab="$(printf '\t')"

die() {
	echo "fetch-installer: $*" >&2
	exit 1
}

verify_sig() {
	d=$1 f=$2 v=${3:-}
	printf '%s' "$PUBKEY" | base64 -d >"$d/pk" 2>/dev/null || return 1
	sed -n 2p "$d/$f.minisig" | base64 -d >"$d/sig" 2>/dev/null || return 1
	sed -n 4p "$d/$f.minisig" | base64 -d >"$d/gsig" 2>/dev/null || return 1
	trusted="$(sed -n 3p "$d/$f.minisig")"
	case "$trusted" in "trusted comment: "*) trusted="${trusted#trusted comment: }" ;; *) return 1 ;; esac
	[ "$(wc -c <"$d/pk")" -eq 42 ] && [ "$(wc -c <"$d/sig")" -eq 74 ] && [ "$(wc -c <"$d/gsig")" -eq 64 ] || return 1
	[ "$(head -c 2 "$d/sig")" = ED ] || return 1
	[ "$(head -c 10 "$d/pk" | tail -c 8 | od -An -tx1)" = "$(head -c 10 "$d/sig" | tail -c 8 | od -An -tx1)" ] || return 1
	{
		printf '\060\052\060\005\006\003\053\145\160\003\041\000'
		tail -c 32 "$d/pk"
	} >"$d/pk.der"
	tail -c 64 "$d/sig" >"$d/sig.raw"
	openssl dgst -blake2b512 -binary "$d/$f" >"$d/hash" || return 1
	openssl pkeyutl -verify -pubin -keyform DER -inkey "$d/pk.der" -rawin -in "$d/hash" -sigfile "$d/sig.raw" >/dev/null 2>&1 || return 1
	{
		cat "$d/sig.raw"
		printf '%s' "$trusted"
	} >"$d/global"
	openssl pkeyutl -verify -pubin -keyform DER -inkey "$d/pk.der" -rawin -in "$d/global" -sigfile "$d/gsig" >/dev/null 2>&1 || return 1
	case "$trusted$tab" in *"${tab}file:$f$tab"*) ;; *) return 1 ;; esac
	[ -z "$v" ] && return 0
	case "$trusted$tab" in *"${tab}version:$v$tab"*) ;; *) return 1 ;; esac
}

command -v curl >/dev/null 2>&1 || die "curl is required"
command -v sha256sum >/dev/null 2>&1 || die "sha256sum is required"
command -v openssl >/dev/null 2>&1 || die "openssl is required (apt-get install openssl)"
if ! openssl dgst -blake2b512 </dev/null >/dev/null 2>&1 || ! openssl pkeyutl -help 2>&1 | grep -q -- -rawin; then
	die "openssl 3.0 or newer with BLAKE2b is required"
fi

want="${1:-latest}"
want="${want#v}"
case "$want" in latest | [0-9]*.[0-9]*.[0-9]*) ;; *) die "version must look like x.y.z" ;; esac

dir="$(mktemp -d "${TMPDIR:-/tmp}/ingrest-installer.XXXXXX")"
dl="https://github.com/$REPO/releases/download"

if [ "$want" = latest ]; then
	curl -fsSL -o "$dir/stable.json" "$dl/channels/stable.json" &&
		curl -fsSL -o "$dir/stable.json.minisig" "$dl/channels/stable.json.minisig" ||
		die "cannot fetch the stable channel manifest"
	verify_sig "$dir" stable.json || die "stable.json is not signed by the Ingrest release key"
	want="$(sed -n 3p "$dir/stable.json.minisig" | tr "$tab" '\n' | sed -n 's/^version://p' | head -n 1)"
	[ -n "$want" ] || die "the signed manifest names no version"
fi

base="$dl/v$want"
curl -fsSL -o "$dir/checksums.txt" "$base/checksums.txt" &&
	curl -fsSL -o "$dir/checksums.txt.minisig" "$base/checksums.txt.minisig" &&
	curl -fsSL -o "$dir/install.sh" "$base/install.sh" ||
	die "cannot fetch release v$want"
verify_sig "$dir" checksums.txt "$want" || die "checksums.txt of v$want is not signed by the Ingrest release key"
(cd "$dir" && grep " install.sh\$" checksums.txt | sha256sum -c - >/dev/null) || die "install.sh does not match the signed checksums"

echo "version: $want"
echo "installer: $dir/install.sh"
echo "sha256: $(sha256sum "$dir/install.sh" | cut -d' ' -f1)"
