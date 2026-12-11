#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

control="DEBIAN/control"
version="$(awk -F': ' '/^Version:/{print $2}' "$control")"
arch="$(awk -F': ' '/^Architecture:/{print $2}' "$control")"
outdir="${1:-$root/dist}"

command -v dpkg-deb >/dev/null 2>&1 || {
    echo "erro: dpkg-deb não encontrado" >&2
    exit 1
}

stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT

tar \
    --exclude=./.git \
    --exclude=./.github \
    --exclude=./.gitignore \
    --exclude=./README.md \
    --exclude=./LICENSE \
    --exclude=./rpm \
    --exclude=./scripts \
    --exclude=./keys \
    --exclude=./dist \
    -cf - . | tar -xf - -C "$stage"

mkdir -p "$outdir"
deb="$outdir/ananicy-debian_${version}_${arch}.deb"
dpkg-deb --build --root-owner-group "$stage" "$deb"
echo "$deb"
