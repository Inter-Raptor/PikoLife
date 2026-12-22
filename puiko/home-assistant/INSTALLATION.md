# Home Assistant · Famille partagée

Cette installation ajoute un composant personnalisé et une carte. Teste d'abord dans une vue séparée. Sauvegarde Home Assistant et exporte tes animaux avant toute manipulation. L'ancienne carte utilisant input_text reste indépendante.

## Installer

1. Copie le dossier custom_components/puiko dans /config/custom_components/puiko. Vérifie que manifest.json est directement dedans.
2. Copie les trois fichiers du dossier web du pack dans /config/www/puiko/. Les fichiers publics de ce dossier ne doivent contenir aucun export privé.
3. Ajoute cette section à configuration.yaml une seule fois. Avec cette liste vide, seuls les administrateurs ont accès à la famille.

```yaml
puiko:
  users: []
```

Pour une tablette avec un compte dédié, ajoute son identifiant utilisateur Home Assistant à la liste users, entre guillemets. Chaque compte autorisé a accès aux données complètes des deux familles, y compris les clés Internet et le courrier. N'ajoute que des comptes de confiance.

4. Vérifie la configuration puis redémarre Home Assistant. Dans les ressources du tableau de bord, ajoute /local/puiko/puiko-famille.js?v=14.0.0 comme module JavaScript.
5. Ajoute une carte manuelle. Choisis l'une des deux configurations ci-dessous.

### Puiko+

```yaml
type: custom:puiko-famille
edition: plus
format: "1:1"
```

### Puiko Classic

```yaml
type: custom:puiko-famille
edition: classic
format: "1:1"
```

Les formats 1:2 et 2:1 sont aussi possibles. Vérifie que le bandeau Famille synchronisée apparaît.

## Première reprise

Sur l'appareil qui possède les animaux, ouvre la nouvelle carte depuis la même adresse Home Assistant et le même profil de navigateur. Si la famille partagée est vide, le bouton Copier ma famille locale peut reprendre les données déjà disponibles sur cette origine. Cette opération transfère aussi les paramètres parentaux, les amitiés, le courrier et les clés de Puiko+ dans le stockage privé de Home Assistant. Vérifie l'origine des données avant de confirmer et ferme ensuite les anciennes cartes. Les anciennes copies locales subsistent.

Un fichier HTML ouvert dans Windows, une ancienne entité input_text sans copie en cache et une autre adresse Web ont des stockages distincts. Pour ces cas, exporte chaque animal en JSON depuis l'ancien jeu et importe-le une seule fois sur la nouvelle carte. Le code ami et le courrier ne suivent pas un export individuel.

## Vérification à deux écrans

1. Ouvre la même édition depuis deux écrans autorisés. Adopte deux animaux sur le premier. Attends l'indication de synchronisation.
2. Sur le deuxième écran, reviens sur l'île. La carte consulte Home Assistant toutes les cinq secondes au repos. Vérifie les deux noms et choisis un autre animal.
3. Nourris-en un puis vérifie la jauge sur l'autre appareil. Un changement simultané de la même sauvegarde provoque un avertissement. En cas de conflit, exporte l'animal local si nécessaire avant de recharger. Les changements sur des animaux distincts peuvent être fusionnés.
4. En cas de coupure, attends le retour de la synchronisation avant de fermer la carte. Les opérations en attente restent en mémoire. La taille maximale de chaque famille est de 1,8 Mo de JSON sérialisé par le composant.

## Mettre à jour ou retirer

Pour mettre à jour, sauvegarde Home Assistant, remplace les fichiers du composant et du dossier www/puiko, actualise le paramètre de version de la ressource et redémarre si le composant a changé. La sauvegarde des familles se trouve dans le stockage privé de Home Assistant. Pour retirer l'intégration, supprime les cartes, la ressource et la section puiko de configuration.yaml, vérifie la configuration puis redémarre. Garde une sauvegarde avant de retirer les fichiers installés. Ne modifie pas manuellement .storage.
