[Accueil](../README.md) · [Installation manuelle](../docs/domotique.md)

# Une commande pour Home Assistant OS

Le script crée **PikoLife** dans la barre latérale, avec une seule vue de type panneau et une carte carrée. La carte est centrée horizontalement et limitée par la hauteur disponible. Cette méthode utilise le terminal de Home Assistant OS, sans HACS, sans mot de passe à transmettre et sans ouvrir de port SSH.

## Installation

1. Fais une sauvegarde de Home Assistant. Vérifie que le chemin de tableau de bord `piko-life` et l’entité `input_text.pikolife_save` sont libres. Si tu joues déjà, exporte ta partie dans **Profil**. N’édite pas la configuration pendant l’installation.
2. Ouvre l’interface Web de l’application **Terminal & SSH**. Le terminal doit disposer de `ha`, `sh`, `curl`, `awk`, `sed`, `cmp`, `sha256sum`, `mktemp` et de l’accès en écriture au dossier de configuration.
3. Consulte [install.sh](install.sh) puis lance la commande ci-dessous. Elle télécharge le script du dépôt dans un fichier temporaire, puis l’exécute si le téléchargement réussit.

```sh
f=$(mktemp) && curl -fsSL https://raw.githubusercontent.com/Inter-Raptor/PikoLife/main/ha/install.sh -o "$f" && sh "$f"
```

4. Si les vérifications passent, réponds **o** pour redémarrer Home Assistant Core maintenant, ou appuie sur Entrée pour reporter le redémarrage. Dans ce dernier cas, lance `ha core restart` plus tard. Le redémarrage interrompt brièvement les automatisations. Il ne redémarre pas la machine entière.
5. Actualise ton navigateur puis ouvre **PikoLife** dans la barre latérale ou le chemin `/piko-life/jeu`. Sur l’écran d’adoption, le bouton noir importe un ancien fichier JSON.

## Ce que le script change

- Il vérifie la configuration initiale avec `ha core check`, télécharge deux fichiers épinglés à la V12 et contrôle leurs empreintes SHA-256 avant adaptation locale de la carte.
- Il conserve une copie privée de `configuration.yaml` dans `pikolife-backup-…/configuration.yaml.bak`. Le fichier voisin `package-path.txt` donne le chemin du package. Ce dossier peut contenir des informations sensibles. Ne le partage pas.
- Il place les fichiers Web dans `www/pikolife-v12/` et la vue dans `pikolife_auto/dashboard.yaml`, sous le dossier de configuration. Le package déclare la sauvegarde, le module frontal chargé par Home Assistant et le tableau de bord. Le jeu est chargé seulement à l’ouverture de la carte.
- Si les packages sont déjà chargés par `!include_dir_named` ou `!include_dir_merge_named`, il dépose `pikolife_auto.yaml` dans le dossier correspondant. Sinon il ajoute la référence au package dans `configuration.yaml` pour les configurations classiques en blocs. Il s’arrête devant les formes non reconnues, notamment `homeassistant: !include ...`. Utilise alors le guide manuel.
- Il contrôle de nouveau la configuration. En cas d’échec signalé par la commande, il tente de retirer ses ajouts et de rétablir le fichier si celui-ci n’a pas changé entre-temps. Il ne modifie aucun fichier de `.storage`. Une nouvelle exécution après succès conserve l’installation existante.
- La vue est en YAML. Pour changer le format ou activer une télécommande déjà configurée, modifie `format` ou `telecommande` dans `pikolife_auto/dashboard.yaml`. La carte automatique utilise `custom:pikolife-auto-card` et une sauvegarde distincte de l’installation manuelle.

## Vérification et retrait

Le contrôle de configuration ne garantit pas le rendu du navigateur. Vérifie que la carte charge, adopte un animal, puis rouvre la vue pour contrôler la sauvegarde. En cas de problème, vérifie les journaux de Home Assistant et les noms des fichiers, puis recharge le navigateur sans cache.

Pour retirer le tableau de bord, exporte d’abord ta partie. Supprime uniquement la référence `pikolife_auto: !include pikolife_auto/package.yaml` si elle a été ajoutée, ainsi que les clés parentes créées par l’installateur si elles sont désormais vides. Si le package est dans un dossier inclus, déplace uniquement son fichier hors de ce dossier. Vérifie avec `ha core check`, puis redémarre Core. Tu peux ensuite retirer les dossiers dédiés `pikolife_auto` et `www/pikolife-v12`. Ne restaure pas l’ancienne configuration complète si des modifications ont eu lieu depuis.
