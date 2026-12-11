#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

outdir="${1:-$root/dist}"

: "${GPG_KEY_ID:?defina GPG_KEY_ID}"
: "${GPG_PASSPHRASE_FILE:?defina GPG_PASSPHRASE_FILE}"

shopt -s nullglob
debs=("$outdir"/*.deb)
rpms=("$outdir"/*.rpm)

if (( ${#debs[@]} == 0 )); then
    echo "erro: nenhum .deb encontrado em $outdir" >&2
    exit 1
fi
if (( ${#rpms[@]} == 0 )); then
    echo "erro: nenhum .rpm encontrado em $outdir" >&2
    exit 1
fi

command -v rpm >/dev/null 2>&1 || {
    echo "erro: rpm não encontrado (necessário para assinar o .rpm)" >&2
    exit 1
}

# Assinatura OpenPGP embutida no RPM. As duas macros cobrem rpm 4.x e 6.x.
for file in "${rpms[@]}"; do
    rpm --define "_gpg_name $GPG_KEY_ID" \
        --define "_openpgp_sign_id $GPG_KEY_ID" \
        --define "_gpg_sign_cmd_extra_args --batch --yes --pinentry-mode loopback --passphrase-file $GPG_PASSPHRASE_FILE" \
        --addsign "$file"
done

# Checksums + assinatura destacada para .deb/.rpm.
(
    cd "$outdir"
    sha256sum ./*.deb ./*.rpm > SHA256SUMS
)

gpg --batch --yes --pinentry-mode loopback --passphrase-file "$GPG_PASSPHRASE_FILE" \
    --armor --detach-sign --output "$outdir/SHA256SUMS.asc" "$outdir/SHA256SUMS"

# Verificação
rpm --import "$root/keys/ananicy-pkgs-signing.asc"
for file in "${rpms[@]}"; do
    rpm -K "$file" >/dev/null
done
(
    cd "$outdir"
    gpg --verify SHA256SUMS.asc SHA256SUMS >/dev/null
    sha256sum -c SHA256SUMS >/dev/null
)

echo "assinaturas geradas em $outdir"
