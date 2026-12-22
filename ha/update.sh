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
case "$old" in v12|v13|v14) ;; *) fail "Version inattendue. Aucun changement.";; esac
target=fd6829d324adb0470af37ea87d2b21cc41b8a7d0fd5f8dfa973c1260f0ed588e
before=$(sha256sum "$web/piko.html" | awk '{print $1}')
card_before=$(sha256sum "$web/piko-card.js" | awk '{print $1}')
card_target=0cd7a4b849709f7cb865e4bc7aa0a5144107aa78590d4987d72ab288fe078ea8
case "$before" in
  "$target"|bae19ab7f5a4edbabbc05b68333a0bf84df15e092dcc7f186516f8ca8d94ffce|30468e7c11977e9035e7f9667cbdae9a166726040421d5c359e55e0e594c19c6) ;;
  *) fail "Jeu personnalisé ou inconnu. Aucun écrasement." ;;
esac
case "$card_before" in
  "$card_target"|b8ab32199e2bf4412b98eb37c687c6360d6f0afa1c58e51b26e6690eb6d0a3cf|37b0235e0028ffd59d691c8bbfe01202bc140e829e84f1a3eca94bcd8510ec81) ;;
  *) fail "Carte personnalisée ou inconnue. Aucun écrasement." ;;
esac
if [ "$before" = "$target" ] && [ "$card_before" = "$card_target" ] && [ "$old" = v14 ]; then
  echo "PikoLife 14.0.0 et sa carte sont déjà à jour."
  exit 0
fi
work=$(mktemp -d ./.piko-upgrade.XXXXXX)
trap 'rm -rf "$work"' EXIT
trap 'exit 1' INT TERM HUP
if [ "$before" != "$target" ]; then
  curl --proto '=https' --proto-redir '=https' -fsSL --retry 2 --max-time 100 https://raw.githubusercontent.com/Inter-Raptor/PikoLife/v14.0.0/piko.html -o "$work/piko.html"
  echo "$target  $work/piko.html" | sha256sum -c - || fail "Téléchargement invalide."
  chmod 644 "$work/piko.html"
fi
sed -e 's/piko\.html?v=12\&format=/piko.html?v=14.0.0\&format=/' -e 's/piko\.html?v=13\.0\.0\&format=/piko.html?v=14.0.0\&format=/' "$web/piko-card.js"  > "$work/piko-card.js"
echo "$card_target  $work/piko-card.js" | sha256sum -c - || fail "Carte incompatible."
chmod 644 "$work/piko-card.js"
printf 'v14\n' > "$work/version"
backup=$(mktemp -d "./pikolife-backup-$old.XXXXXX")
cp -p "$web/piko.html" "$web/piko-card.js" "$app/version" "$backup/"
echo "Sauvegarde des fichiers dans $root/$backup"
echo "$before  $web/piko.html" | sha256sum -c - || fail "Modification simultanée."
echo "$card_before  $web/piko-card.js" | sha256sum -c - || fail "Modification simultanée."
if [ -f "$work/piko.html" ]; then mv "$work/piko.html" "$web/piko.html"; fi
if ! mv "$work/piko-card.js" "$web/piko-card.js" || ! mv "$work/version" "$app/version"; then
  cp -p "$backup/piko.html" "$backup/piko-card.js" "$web/"
  fail "Mise à jour interrompue. Fichiers précédents restaurés."
fi
echo "PikoLife 14.0.0 et carte à jour. Recharge le tableau de bord sans cache."
