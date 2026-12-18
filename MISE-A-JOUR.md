# Mettre PikoLife à jour

**Avant de commencer**, ouvre Menu → Profil → Exporter sur chaque appareil et conserve son fichier JSON. Les parties du navigateur, du widget et de Home Assistant sont indépendantes. La bêta avait une sauvegarde séparée. Si tu veux garder sa partie, exporte-la puis importe-la volontairement dans la version stable. L’import remplace la partie active.

## Home Assistant installé par Terminal & SSH

Si tu as installé le tableau de bord PikoLife avec la commande automatique, ferme les onglets du jeu puis colle cette ligne dans Terminal & SSH.

```sh
f=$(mktemp) && curl -fsSL https://raw.githubusercontent.com/Inter-Raptor/PikoLife/main/ha/update.sh -o "$f" && sh "$f"
```

Le [script](ha/update.sh) reconnaît la V12 officielle, contrôle le SHA-256 du nouveau fichier avant de le remplacer et affiche le dossier de sauvegarde. Il conserve le chemin historique `www/pikolife-v12/`, le tableau de bord, les tuiles, les réglages de la carte et `input_text.pikolife_save`. Aucun redémarrage nécessaire. Recharge avec Ctrl + F5 puis vérifie Menu → Profil → Mises à jour. Si le script refuse un fichier modifié, garde ta copie et vérifie ton installation avant tout remplacement.

Si la V13 est déjà sur le disque mais que le profil affiche encore sept boutons, relance la même commande. Elle corrige aussi la référence du jeu dans la carte officielle sans télécharger le HTML à nouveau. Le nom du dossier reste volontairement identique. Dans Chrome, ouvre le tableau de bord, appuie sur F12, puis fais un clic droit sur le bouton d’actualisation et choisis de vider le cache et de forcer l’actualisation. Ferme les outils avec F12. Ne supprime pas les données du site. Vérifie que **Langue** et **Mises à jour** sont visibles dans le profil.

Pour revenir à la V12, utilise la sauvegarde créée lors du passage de V12 à V13 (le dossier dont le nom contient `backup-v12`). Si elle contient `piko-card.js`, restaure-le aussi dans `www/pikolife-v12/`. Ensuite, ferme les vues et recopie depuis le dossier de sauvegarde affiché le fichier `piko.html` dans `www/pikolife-v12/` et `version` dans `pikolife_auto/`. Recharge le navigateur.

Si tu as installé manuellement la carte avec `/local/piko.html`, remplace uniquement le fichier correspondant dans `www/` par [piko.html](https://github.com/Inter-Raptor/PikoLife/releases/latest/download/piko.html). Conserve la même entité de sauvegarde.

## Carte HACS

Pour [PikoLife-Card](https://github.com/Inter-Raptor/PikoLife-Card), utilise la mise à jour proposée par HACS et recharge le tableau de bord. Conserve ton entrée Texte. Inutile d’installer HACS pour mettre à jour la version SSH.

## Widget Windows

1. Exporte la partie et quitte le widget depuis son icône près de l’horloge.
2. Télécharge [le ZIP V13](https://github.com/Inter-Raptor/PikoLife/releases/download/v13.0.0/PikoLife-Widget-Windows-v13.zip). Extrais tout puis ouvre Widget → Installer.cmd. Utilise le même compte Windows.
3. Le profil reste dans `%LOCALAPPDATA%\PikoLifeWidget\Profil`. Conserve ce dossier. Vérifie ton animal et son niveau au premier lancement.
4. Pour une prochaine version du jeu, ouvre Profil → Mises à jour → Vérifier. Si Installer apparaît, confirme le téléchargement. Le widget vérifie le SHA-256 avant remplacement et garde une copie dans `Jeu\piko.html.bak`. Une évolution du programme Windows lui-même demandera le nouveau ZIP.

## Navigateur et HTML

Sur [le site](https://pikolife.atomicporpoise64.chatgpt.site), recharge dans le même navigateur et garde les données du site. Pour un fichier téléchargé, ferme le jeu, conserve une copie du fichier actuel puis remplace-le par [la dernière version](https://github.com/Inter-Raptor/PikoLife/releases/latest/download/piko.html) au même emplacement et sous le même nom. Si nécessaire, importe le JSON à l’adoption.

Le bouton jaune Auto active ou coupe la vérification quotidienne sur GitHub. Le vert lance une vérification immédiate. Sans Internet le jeu reste utilisable. Aucune mise à jour ne s’installe sans ton intervention sur les versions locales.
