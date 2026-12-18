#!/bin/sh
# PikoLife • Terminal & SSH • installation automatique uniquement
set -eu
umask 077
fail(){ echo "PikoLife — $*" >&2; exit 1; }
for root in /config /homeassistant; do
  [ -f "$root/pikolife_auto/version" ] && break
done
cd "$root" || fail "Installation introuvable."
app=pikolife_auto
web=www/pikolife-v12
for dir in "$app" www "$web"; do
  [ -d "$dir" ] && [ ! -L "$dir" ] || fail "Dossier inattendu. Aucun changement."
done
for file in "$app/version" "$app/dashboard.yaml" "$web/piko.html" "$web/piko-card.js"; do
  [ -f "$file" ] && [ ! -L "$file" ] || fail "Installation SSH incomplète. Aucun changement."
done
old=$(cat "$app/version")
case "$old" in v12|v13) ;; *) fail "Version inattendue. Aucun changement.";; esac
target=bae19ab7f5a4edbabbc05b68333a0bf84df15e092dcc7f186516f8ca8d94ffce
before=$(sha256sum "$web/piko.html" | awk '{print $1}')
if [ "$before" = "$target" ]; then echo "PikoLife 13.0.0 est déjà installé."; exit 0; fi
[ "$before" = 30468e7c11977e9035e7f9667cbdae9a166726040421d5c359e55e0e594c19c6 ] || fail "Fichier personnalisé ou version inconnue. Aucun écrasement."
work=$(mktemp -d ./.piko-upgrade.XXXXXX)
trap 'rm -rf "$work"' EXIT
trap 'exit 1' INT TERM HUP
curl --proto '=https' --proto-redir '=https' -fsSL --retry 2 --max-time 100 https://raw.githubusercontent.com/Inter-Raptor/PikoLife/v13.0.0/piko.html -o "$work/piko.html"
echo "$target  $work/piko.html" | sha256sum -c - || fail "Téléchargement invalide."
backup=$(mktemp -d ./pikolife-backup-v12.XXXXXX)
cp -p "$web/piko.html" "$app/version" "$backup/"
echo "Sauvegarde des fichiers dans $root/$backup"
printf 'v13\n' > "$work/version"
chmod 644 "$work/piko.html"
echo "$before  $web/piko.html" | sha256sum -c - || fail "Modification simultanée."
mv "$work/piko.html" "$web/piko.html"
mv "$work/version" "$app/version" || { cp -p "$backup/piko.html" "$web/piko.html"; fail "Restauration V12."; }
echo "PikoLife 13.0.0 installé. Actualise le tableau de bord avec Ctrl + F5."
