#!/bin/bash
# Verify the committed recipe tree signature.
#
#   scripts/verify-recipes.sh
#   ZPKG=/path/to/zpkg scripts/verify-recipes.sh
#
# This is the same check CI runs: the manifest signature, key ID, expiry,
# generation and every file hash are verified with keys/recipes-signing.pub.
# It exits non-zero on an unsigned, tampered or expired tree.

set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
cd "$repo"

[ -f recipes.manifest ] || {
	echo "verify-recipes: recipes.manifest is missing (run scripts/sign-recipes.sh)" >&2
	exit 1
}
[ -f recipes.manifest.sig ] || {
	echo "verify-recipes: recipes.manifest.sig is missing (run scripts/sign-recipes.sh)" >&2
	exit 1
}
[ -f keys/recipes-signing.pub ] || {
	echo "verify-recipes: keys/recipes-signing.pub is missing" >&2
	exit 1
}

ZPKG=${ZPKG:-zpkg}
command -v "$ZPKG" >/dev/null 2>&1 || {
	echo "verify-recipes: zpkg not found (set ZPKG=/path/to/zpkg)" >&2
	exit 1
}

tmp=$(mktemp -d "${TMPDIR:-/tmp}/zignos-verify.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/root/etc/zpkg/trusted.d" "$tmp/root/usr/share/zignos"
cp keys/recipes-signing.pub "$tmp/root/etc/zpkg/trusted.d/recipes-signing.pub"

ZPKG_ROOT="$tmp/root" \
	ZPKG_DB="$tmp/db" \
	ZPKG_TRUSTED_KEYS="$tmp/root/etc/zpkg/trusted.d" \
	"$ZPKG" sync -n --from "$repo"

keyid=$(sed -n 's/^  "keyid": "\(.*\)",$/\1/p' recipes.manifest)
generation=$(sed -n 's/^  "generation": \([0-9]*\),$/\1/p' recipes.manifest)
expires_at=$(sed -n 's/^  "expires": "\(.*\)",$/\1/p' recipes.manifest)
echo "verify-recipes: OK (generation $generation, expires $expires_at, key $keyid)"
