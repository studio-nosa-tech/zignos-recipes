#!/bin/bash
# Sign this recipe tree for the current commit.
#
# The private key never lives in this repository. Keep it on the offline
# signing USB and point ZIGNOS_SIGNING_KEY at it (or pass --key PATH):
#
#   ZIGNOS_SIGNING_KEY=/media/zignos-signing/zignos-recipes.key \
#     scripts/sign-recipes.sh
#
# This writes recipes.manifest and recipes.manifest.sig, verifies the whole
# tree against keys/recipes-signing.pub, and stages both files in git.
#
# Options:
#   --key PATH       private key (default: $ZIGNOS_SIGNING_KEY)
#   --expires SPEC   manifest lifetime (default: $ZIGNOS_SIGNING_EXPIRES or 180d)
#   --no-stage       do not run git add
#   -h, --help       show this help

set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
cd "$repo"

key=${ZIGNOS_SIGNING_KEY:-}
expires=${ZIGNOS_SIGNING_EXPIRES:-180d}
stage=1

usage() {
	sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'
}

while [ $# -gt 0 ]; do
	case "$1" in
	--key)
		[ $# -ge 2 ] || { echo "sign-recipes: --key needs a path" >&2; exit 2; }
		key=$2
		shift 2
		;;
	--expires)
		[ $# -ge 2 ] || { echo "sign-recipes: --expires needs a value" >&2; exit 2; }
		expires=$2
		shift 2
		;;
	--no-stage)
		stage=0
		shift
		;;
	-h | --help)
		usage
		exit 0
		;;
	*)
		echo "sign-recipes: unknown argument: $1" >&2
		exit 2
		;;
	esac
done

[ -n "$key" ] || {
	echo "sign-recipes: set ZIGNOS_SIGNING_KEY or pass --key PATH" >&2
	exit 2
}
[ -f "$key" ] || {
	echo "sign-recipes: private key not found: $key" >&2
	exit 2
}
key=$(realpath "$key")

case "$key" in
"$repo"/*)
	echo "sign-recipes: refusing a private key inside the recipe tree: $key" >&2
	exit 1
	;;
esac

if [ -n "$(find "$key" -perm /077 -print -quit)" ]; then
	echo "sign-recipes: private key permissions are too open: $key" >&2
	echo "sign-recipes: run: chmod 600 \"$key\"" >&2
	exit 1
fi

[ -f keys/recipes-signing.pub ] || {
	echo "sign-recipes: keys/recipes-signing.pub is missing" >&2
	echo "sign-recipes: publish the official public key before signing" >&2
	exit 1
}

ZPKG=${ZPKG:-zpkg}
command -v "$ZPKG" >/dev/null 2>&1 || {
	echo "sign-recipes: zpkg not found (set ZPKG=/path/to/zpkg)" >&2
	exit 1
}

if command -v git >/dev/null 2>&1 && [ -d .git ]; then
	if ! git diff --quiet; then
		echo "sign-recipes: unstaged changes are not allowed in a signed tree" >&2
		echo "sign-recipes: run 'git add -A' first:" >&2
		git diff --stat >&2
		exit 1
	fi
	untracked=$(git status --porcelain --untracked-files=all | awk '$1 == "??"')
	if [ -n "$untracked" ]; then
		echo "sign-recipes: untracked files are not allowed in a signed tree" >&2
		echo "sign-recipes: run 'git add -A' first, then remove anything unintended:" >&2
		printf '%s\n' "$untracked" >&2
		exit 1
	fi
	ignored=$(git status --porcelain --ignored=matching | awk '$1 == "!!"')
	if [ -n "$ignored" ]; then
		echo "sign-recipes: ignored files are not allowed in a signed tree" >&2
		echo "sign-recipes: move them outside the repository (especially private keys):" >&2
		printf '%s\n' "$ignored" >&2
		exit 1
	fi
	echo "sign-recipes: staged changes to be signed:"
	git status --short
fi

echo "sign-recipes: signing $repo (expires $expires)"
"$ZPKG" sign-recipes --key "$key" --expires "$expires" "$repo"

badmodes=$(grep -E '"mode": "0[0-7][2367][2367]"' recipes.manifest | head -5 || true)
if [ -n "$badmodes" ]; then
	echo "sign-recipes: group/other-writable file modes detected" >&2
	echo "sign-recipes: this filesystem does not preserve Unix modes (for example /mnt/d under WSL)" >&2
	echo "sign-recipes: copy the tree to ext4 (or sign inside the Linux build VM) and retry:" >&2
	printf '%s\n' "$badmodes" >&2
	exit 1
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/zignos-sign.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/root/etc/zpkg/trusted.d" "$tmp/root/usr/share/zignos"
cp keys/recipes-signing.pub "$tmp/root/etc/zpkg/trusted.d/recipes-signing.pub"

echo "sign-recipes: verifying the signed tree with keys/recipes-signing.pub"
ZPKG_ROOT="$tmp/root" \
	ZPKG_DB="$tmp/db" \
	ZPKG_TRUSTED_KEYS="$tmp/root/etc/zpkg/trusted.d" \
	"$ZPKG" sync -n --from "$repo"

if [ "$stage" = 1 ] && command -v git >/dev/null 2>&1 && [ -d .git ]; then
	git add recipes.manifest recipes.manifest.sig
	echo "sign-recipes: staged recipes.manifest and recipes.manifest.sig"
fi

keyid=$(sed -n 's/^  "keyid": "\(.*\)",$/\1/p' recipes.manifest)
generation=$(sed -n 's/^  "generation": \([0-9]*\),$/\1/p' recipes.manifest)
expires_at=$(sed -n 's/^  "expires": "\(.*\)",$/\1/p' recipes.manifest)
echo "sign-recipes: generation $generation, expires $expires_at"
echo "sign-recipes: key ID $keyid"
echo "sign-recipes: commit the manifest and signature before pushing"
