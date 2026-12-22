#!/bin/sh
# PikoLife V14 | Home Assistant OS | Terminal & SSH
set -eu
umask 077
fail(){ printf 'PikoLife — %s\n' "$*" >&2; exit 1; }
for tool in ha curl sha256sum awk sed cmp mktemp; do
  command -v "$tool" >/dev/null || fail "Commande absente : $tool"
done
root=
for path in /config /homeassistant; do
  if [ -f "$path/configuration.yaml" ]; then root=$path; break; fi
done
[ -n "$root" ] || fail "Ouvre Terminal & SSH dans Home Assistant OS."
cd "$root"
cfg=configuration.yaml
[ -w "$cfg" ] && [ ! -L "$cfg" ] || fail "configuration.yaml doit être un fichier normal accessible en écriture."
work=$(mktemp -d ./.pikolife.XXXXXX)
backup="pikolife-backup-$(date +%Y%m%d-%H%M%S)-$$"
web=www/pikolife-v12
app=pikolife_auto
pkg=$app/package.yaml
edit=0
changed=0
active=0
doneok=0
mounted=0
createdapp=0
createdweb=0
cleanup(){
  code=$?
  trap - EXIT INT TERM HUP
  set +e
  if [ "$doneok" = 0 ] && [ "$active" = 1 ]; then
    echo "Installation interrompue. Annulation des ajouts."
    if [ "$changed" = 1 ]; then
      if cmp -s "$cfg" "$work/proposed"; then
        cp -p "$backup/configuration.yaml.bak" "$work/restore" && mv "$work/restore" "$cfg" || { echo "Restaure $backup/configuration.yaml.bak"; exit 1; }
      else
        echo "Configuration modifiée entre-temps. Vérifie $backup avant toute restauration."
        exit 1
      fi
    fi
    if [ "$mounted" = 1 ] && cmp -s "$pkg" "$work/package"; then rm -f "$pkg"; fi
    if [ "$createdapp" = 1 ]; then rm -f "$app/dashboard.yaml" "$app/package.yaml" "$app/version"; rmdir "$app"; fi
    if [ "$createdweb" = 1 ]; then rm -f "$web/piko.html" "$web/piko-card.js"; rmdir "$web"; fi
  fi
  rm -rf "$work"
  exit "$code"
}
trap cleanup EXIT
trap 'exit 1' INT TERM HUP
if [ -e "$app" ] || [ -L "$app" ] || [ -e "$web" ] || [ -L "$web" ]; then
  if [ -f "$app/version" ] && [ "$(cat "$app/version")" = v14 ] && [ -f "$web/piko.html" ] && [ -f "$web/piko-card.js" ] && [ -f "$app/dashboard.yaml" ]; then
    echo "PikoLife V14 est déjà installé. Si la tuile affiche la V12, lance ha/update.sh."
    echo "Après redémarrage, ouvre /piko-life/jeu"
    exit 0
  fi
  if [ -f "$app/version" ] && grep -Eq "^v1[23]$" "$app/version"; then
    fail "Ancienne version détectée. Utilise ha/update.sh pour la mise à jour."
  fi
  fail "Un dossier cible existe déjà. Aucun écrasement."
fi
cp -p "$cfg" "$work/original"
# Read just the package path. Other integrations may contain unindented lists.
LC_ALL=C awk '
function reject(reason){print "PikoLife : configuration.yaml, ligne " NR " — " reason > "/dev/stderr"; bad=1; exit 2}
function spaces(s){match(s,/^ */);return RLENGTH}
function pad(n, r){r="";while(n>0){r=r " ";n--} return r}
function body(s){sub(/[ \t]*#.*/,"",s);sub(/[ \t]+$/,"",s);return s}
function insert(){
 if(!h) printf "%shomeassistant:%s\n",prefix,cr
 if(!p) printf "%spackages:%s\n",pad(indent),cr
 printf "%spikolife_auto: !include pikolife_auto/package.yaml%s\n",pad(child),cr
}
{
 line[NR]=$0
 if(NR==1 && sub(/\r$/,""))cr="\r"
 sub(/\r$/,"")
 if(NR==1)sub(/^\357\273\277/,"")
 if($0~/^[ \t]*(#|$)/)next
 if($0~/^---([ \t]|$)/){if(seen || opened)reject("plusieurs documents YAML");opened=1;next}
 if(body($0)=="..."){finish=NR;next}
 if(finish)reject("contenu après la fin du document")
 if(!seen && $0~/^[ \t]*[\[{]/)reject("configuration en ligne")
 if($0~/^ *\t/)reject("tabulation en début de ligne")
 n=spaces($0)
 if(!seen){base=n;prefix=pad(n);seen=1}
 if(n<base)reject("indentation de la racine")
 key=body(substr($0,n+1))
 sub(/^["\047]homeassistant["\047] *:/,"homeassistant:",key)
 sub(/^["\047]packages["\047] *:/,"packages:",key)
 if(n==base){
   inha=0;inp=0
   if(key~/^homeassistant *:/){
     if(h)reject("section homeassistant répétée")
     if(key!~/^homeassistant *:$/)reject("homeassistant externe ou en ligne")
     h=NR;inha=1
   }else if(key~/^<< *:/ || key~/^\? /)reject("fusion de clés à la racine")
   next
 }
 if(!inha)next
 if(!indent)indent=n
 if(n<indent)reject("indentation de homeassistant")
 if(n==indent){
   inp=0
   if(key~/^<< *:/)reject("fusion de clés dans homeassistant")
   if(key~/^packages *:/){
     if(p)reject("section packages répétée")
     p=NR;inp=1;value=key;sub(/^packages *: */,"",value)
     if(value!=""){
       if(value!~/^!include_dir_(merge_)?named[ \t]+/)reject("packages externe ou en ligne")
       split(value,a,/[ \t]+/)
       sub(/^!include_dir_(merge_)?named[ \t]+/,"",value)
       sub(/^["\047]/,"",value);sub(/["\047]$/,"",value)
       sub(/^\.(\/)/,"",value);sub(/^\/(homeassistant|config)\//,"",value)
       if(value!~/^[a-zA-Z0-9_.\/-]+$/)reject("chemin de packages non reconnu")
       print a[1],value > target
     }
   }
 }else if(inp && !child)child=n
}
END{
 if(bad || !NR)exit 2
 if(!indent)indent=base+2
 if(!child)child=indent+2
 for(i=1;i<=NR;i++){
    if(i==finish && !h)insert()
    print line[i]
    if((i==h && !p)||(i==p && !value))insert()
 }
 if(!h && !finish)insert()
}' target="$work/dir" "$work/original" > "$work/proposed" || fail "Analyse YAML interrompue. Aucun changement."
if grep -Eq '^[^#]*(pikolife_auto|pikolife_save|piko-life:|pikolife-v12)' "$cfg"; then fail "PikoLife déjà référencé dans configuration.yaml."; fi
if [ -s "$work/dir" ]; then
  read -r mode folder < "$work/dir"
  case "$folder" in /*|*..*|'') fail "Dossier de packages non pris en charge.";; esac
  folder=${folder%/}
  [ -d "$folder" ] && [ ! -L "$folder" ] || fail "Dossier de packages introuvable ou lien symbolique."
  case "$(cd "$folder" && pwd -P)" in "$(pwd -P)"/*) ;; *) fail "Dossier hors configuration.";; esac
  pkg="$folder/pikolife_auto.yaml"
  [ ! -e "$pkg" ] && [ ! -L "$pkg" ] || fail "Package déjà présent."
else
  edit=1
fi
echo "Vérification de la configuration actuelle…"
ha core check || fail "Corrige d’abord la configuration existante."
base=https://raw.githubusercontent.com/Inter-Raptor/PikoLife/v14.0.0
echo "Téléchargement de PikoLife V14…"
for file in piko.html piko-card.js; do
  curl -fsSL --proto '=https' --proto-redir '=https' --max-time 90 --retry 2 "$base/$file" -o "$work/$file"
done
(cd "$work"; sha256sum -c - <<'HASH'
fd6829d324adb0470af37ea87d2b21cc41b8a7d0fd5f8dfa973c1260f0ed588e  piko.html
44bc42431b6d3d896e2168a3fc60e52a5018cf26e922e2cd27dd9b0331ec4532  piko-card.js
HASH
) || fail "Téléchargement non conforme."
sed -e "s@state=obj?.state,@state=obj?.state==='unknown'\&\&obj.attributes.max===255\&\&!this.seenSave?'':obj?.state,@" -e "s@let signature=JSON@if(state \&\& state!=='?')this.seenSave=true;let signature=JSON@" -e 's@/local/piko.html?v=12@/local/pikolife-v12/piko.html?v=14.0.0@g' -e "s/'piko-card'/'pikolife-auto-card'/g" -e "s@this.frame.style.maxWidth=shape@this.frame.style.maxWidth=shape==='1:1'?'min(780px, calc(100dvh - 92px))':shape@" "$work/piko-card.js" > "$work/card"
cat > "$work/base" <<'YAML'
input_text:
  pikolife_save:
    name: PikoLife
    min: 0
    max: 255
    icon: mdi:content-save
frontend:
  extra_module_url:
    - /local/pikolife-v12/piko-card.js?v=14.0.0
lovelace:
  dashboards:
    piko-life:
      mode: yaml
      title: PikoLife
      icon: mdi:paw
      show_in_sidebar: true
      require_admin: false
      filename: pikolife_auto/dashboard.yaml
YAML
if [ "${mode:-}" = '!include_dir_merge_named' ]; then
  { echo 'pikolife_auto:'; sed 's/^/  /' "$work/base"; } > "$work/package"
else
  cp "$work/base" "$work/package"
fi
cat > "$work/dashboard" <<'YAML'
title: PikoLife
views:
  - title: PikoLife
    path: jeu
    type: panel
    cards:
      - type: custom:pikolife-auto-card
        entity: input_text.pikolife_save
        format: "1:1"
        telecommande: false
YAML
cmp -s "$cfg" "$work/original" || fail "Le fichier a changé. Relance la commande."
mkdir "$backup"
cp -p "$work/original" "$backup/configuration.yaml.bak"
printf '%s\n' "$pkg" > "$backup/package-path.txt"
echo "Sauvegarde : $root/$backup"
active=1
mkdir "$app"; createdapp=1
mkdir -p www
mkdir "$web"; createdweb=1
cp "$work/piko.html" "$web/piko.html"
cp "$work/card" "$web/piko-card.js"
cp "$work/dashboard" "$app/dashboard.yaml"
chmod 755 "$web" "$app"
chmod 644 "$web/piko.html" "$web/piko-card.js" "$app/dashboard.yaml"
(set -C; cat "$work/package" > "$pkg")
mounted=1
chmod 644 "$pkg"
if [ "$edit" = 1 ]; then
  cp -p "$work/original" "$work/new"
  cat "$work/proposed" > "$work/new"
  cmp -s "$cfg" "$work/original" || fail "Le fichier a changé."
  mv "$work/new" "$cfg"; changed=1
fi
echo "Vérification avec PikoLife…"
ha core check || fail "Configuration refusée."
echo v14 > "$app/version"
doneok=1
echo "Installation terminée. Après redémarrage, actualise le navigateur puis ouvre PikoLife dans la barre latérale (/piko-life/jeu)."
echo "Le redémarrage de Home Assistant interrompt brièvement les automatisations."
if [ -t 0 ]; then
  printf "Redémarrer Home Assistant maintenant ? [o/N] "
  read -r answer || answer=n
  case "$answer" in o|O|oui|Oui|OUI) ha core restart; exit 0;; esac
fi
echo "Quand tu seras prêt, lance : ha core restart"
