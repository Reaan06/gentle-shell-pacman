#!/usr/bin/env bash
# Se corre una sola vez, en tu PC, dentro de este repo ya clonado.
# Crea la llave que firma los paquetes, guarda la privada como secreto de GitHub
# y sube la pública. La privada queda solo en tu PC y en ese secreto.
set -euo pipefail
cd "$(dirname "$0")"

repo="$(gh repo view --json nameWithOwner --jq .nameWithOwner)"
dueno="${repo%%/*}"
export GNUPGHOME="$HOME/.local/share/gentle-shell-pacman"
mkdir -p "$GNUPGHOME"
chmod 700 "$GNUPGHOME"

huella() {
  gpg --batch --with-colons --list-secret-keys 2>/dev/null | awk -F: '$1 == "fpr" {print $10; exit}'
}
if [[ -z "$(huella)" ]]; then
  # Sin contraseña: GitHub Actions tiene que firmar sin nadie delante.
  gpg --batch --passphrase '' --quick-generate-key \
    "$repo <$dueno@users.noreply.github.com>" ed25519 sign never
fi
llave="$(huella)"

gpg --armor --export "$llave" > gentle-shell.asc
sed -i "s/HUELLA_DE_LA_LLAVE/$llave/g" README.md
git add gentle-shell.asc README.md
git diff --cached --quiet || git commit --message "Agrega la llave pública"
git push

gpg --batch --armor --export-secret-keys "$llave" | gh secret set GPG_PRIVATE_KEY --repo "$repo"
gh variable set SIGNING_KEY --repo "$repo" --body "$llave"

echo
echo "Listo. Huella de la llave: $llave"
echo "Guarda una copia de $GNUPGHOME en un lugar seguro."
