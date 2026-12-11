#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

control="DEBIAN/control"
version="$(awk -F': ' '/^Version:/{print $2}' "$control" | cut -d- -f1)"
release="$(awk -F': ' '/^Version:/{print $2}' "$control" | cut -d- -f2)"
outdir="${1:-$root/dist}"

command -v rpmbuild >/dev/null 2>&1 || {
    echo "erro: rpmbuild não encontrado (instale rpm-build)" >&2
    exit 1
}

topdir="$(mktemp -d)"
trap 'rm -rf "$topdir"' EXIT
mkdir -p "$topdir/SOURCES" "$topdir/SPECS" "$outdir"

tar \
    --exclude=./.git \
    --exclude=./.github \
    --exclude=./.gitignore \
    --exclude=./README.md \
    --exclude=./LICENSE \
    --exclude=./rpm \
    --exclude=./scripts \
    --exclude=./dist \
    -czf "$topdir/SOURCES/ananicy-cpp-${version}.tar.gz" \
    --transform "s,^,ananicy-cpp-${version}/," \
    etc usr

cp rpm/ananicy-cpp.spec "$topdir/SPECS/"
rpmbuild -bb "$topdir/SPECS/ananicy-cpp.spec" \
    --define "_topdir $topdir" \
    --define "pkg_version $version" \
    --define "pkg_release $release"

# The internal RPM package name stays ananicy-cpp so upgrades keep working;
# only the file name follows the repository name.
while IFS= read -r -d '' rpm; do
    base="$(basename "$rpm")"
    cp -v "$rpm" "$outdir/ananicy-pkgs_${base#ananicy-cpp-}"
done < <(find "$topdir/RPMS" -name '*.rpm' -print0)
