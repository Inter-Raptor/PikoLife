# Mettre PikoLife à jour

**Avant de commencer**, ouvre Menu → Profil → Exporter sur chaque appareil et conserve son fichier JSON. Les parties du navigateur, du widget et de Home Assistant sont indépendantes. La bêta avait une sauvegarde séparée. Si tu veux garder sa partie, exporte-la puis importe-la volontairement dans la version stable. L’import remplace la partie active.

## Home Assistant installé par Terminal & SSH

### Mettre à jour le tableau de bord installé par SSH

1. Dans le jeu, ouvre **Menu → Profil → Exporter** et garde le fichier JSON. Ferme les onglets du jeu.
2. Dans Home Assistant, ouvre **Terminal & SSH**. Colle cette commande sur une seule ligne et appuie sur Entrée.

```sh
curl -fsSL https://raw.githubusercontent.com/Inter-Raptor/PikoLife/main/ha/update.sh -o /tmp/piko-update.sh && sh /tmp/piko-update.sh
```

3. Ouvre PikoLife et fais **Ctrl + F5**. Dans **Menu → Profil → Mises à jour**, vérifie que la version est **13.0.0**. Ton animal et ta progression doivent toujours être là.

**Le profil affiche encore les sept boutons de la V12 ?** Relance la commande ci-dessus, même si le terminal indique déjà V13. Elle corrige aussi l’adresse du jeu dans la tuile. Dans Chrome sous Windows, appuie sur **F12**, fais un clic droit sur la flèche d’actualisation, puis choisis **Vider le cache et effectuer une actualisation forcée**. Referme les outils avec **F12**. Inutile de redémarrer Home Assistant ou de réinitialiser ton animal.

Le [script](ha/update.sh) vérifie les empreintes SHA-256 et affiche le dossier de sauvegarde. Il conserve le chemin historique `www/pikolife-v12/`, le tableau de bord, les tuiles et `input_text.pikolife_save`. Ne supprime pas les données du site. Si le script refuse un fichier personnalisé, garde ta copie.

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
