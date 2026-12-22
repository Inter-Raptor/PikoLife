# Mise à jour vers 14.0.0

[Pack et notes](https://github.com/Inter-Raptor/PikoLife/releases/tag/v14.0.0) · [Guide de migration des animaux](puiko/README.md)

Exporte chaque animal avant de commencer. Garde le même chemin et le même navigateur pour conserver ton profil et ton courrier. Les fichiers JSON individuels ne contiennent pas les codes amis. Les versions de test dépourvues de vérification automatique demandent une dernière mise à jour manuelle.

- [Installer le widget de la même édition](puiko/windows/INSTALLATION.md)
- [Installer la nouvelle carte famille synchronisée](puiko/home-assistant/INSTALLATION.md)
- Pour les fichiers HTML, remplace le jeu par celui de la même édition au même emplacement. Ouvre ensuite Mes animaux ou Famille + → Mises à jour.

## Home Assistant installé par Terminal & SSH

### Mettre à jour le tableau de bord installé par SSH

1. Dans le jeu, ouvre **Menu → Profil → Exporter** et garde le fichier JSON. Ferme les onglets du jeu.
2. Dans Home Assistant, ouvre **Terminal & SSH**. Colle cette commande sur une seule ligne et appuie sur Entrée.

```sh
curl -fsSL https://raw.githubusercontent.com/Inter-Raptor/PikoLife/main/ha/update.sh -o /tmp/piko-update.sh && sh /tmp/piko-update.sh
```

3. Ouvre PikoLife et fais **Ctrl + F5**. Dans **Mes animaux → Mises à jour**, vérifie que la version est **14.0.0**. Ton animal et ta progression doivent toujours être là.

**Le profil affiche encore les sept boutons de la V12 ?** Relance la commande ci-dessus, même si le terminal indique déjà V14. Elle corrige aussi l’adresse du jeu dans la tuile. Dans Chrome sous Windows, appuie sur **F12**, fais un clic droit sur la flèche d’actualisation, puis choisis **Vider le cache et effectuer une actualisation forcée**. Referme les outils avec **F12**. Inutile de redémarrer Home Assistant ou de réinitialiser ton animal.

Le [script](ha/update.sh) vérifie les empreintes SHA-256 et affiche le dossier de sauvegarde. Il conserve le chemin historique `www/pikolife-v12/`, le tableau de bord, les tuiles et `input_text.pikolife_save`. Ne supprime pas les données du site. Si le script refuse un fichier personnalisé, garde ta copie.

