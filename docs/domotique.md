[Accueil](../README.md) · [Architecture](technique.md)

# Installer PikoLife dans Home Assistant

[Ajouter une carte après installation par commande](../README.md#tableau-de-bord-personnel) · [Retirer PikoLife](../README.md#retirer-pikolife)

La carte charge le jeu dans une fenêtre intégrée. Elle utilise une entrée Texte pour partager une partie entre les écrans. La télécommande reste facultative.

## 1. Installer les deux fichiers

Copie [piko.html](../piko.html) et [piko-card.js](../piko-card.js) dans `/config/www/`. Si tu viens de créer `www`, redémarre Home Assistant. Les fichiers de ce dossier sont ceux du jeu. N’y place pas de sauvegarde personnelle.

## 2. Créer la sauvegarde

Dans **Paramètres → Appareils et services → Entrées**, crée une entrée **Texte** nommée Piko, minimum 0 et maximum 255 caractères. Laisse la valeur vide au départ et vérifie l’identifiant `input_text.piko`. Pour une mise à jour, conserve la valeur existante. Pour deux parties séparées, utilise deux entités distinctes.

## 3. Ajouter le module et la carte

Dans les ressources des tableaux de bord, ajoute `/local/piko-card.js?v=12` comme **module JavaScript**. Active le mode avancé du profil si nécessaire. Actualise l’interface et ajoute une carte manuelle.

```yaml
type: custom:piko-card
entity: input_text.piko
format: "1:1"
telecommande: false
```

[carte.yaml](../carte.yaml) active la télécommande. Utilise cette variante sur un seul écran récepteur. Les valeurs de format sont `"1:1"`, `"1:2"`, `"2:1"` et `"auto"`. En automatique, la carte passe en portrait sous 340 px, en carré de 340 à 719 px et en paysage à partir de 720 px. Le choix dans Profil ajuste l’affichage en cours. Le YAML définit le format au chargement.

## 4. Tester avant de connecter les boutons

Adopte un animal, donne-lui un prénom, fais un soin puis recharge la vue. Ouvre la même carte sur un autre écran et vérifie le prénom. Si deux appareils jouent au même instant, la dernière écriture remplace la précédente. Le mode développeur ne publie pas ses essais. Un écran au premier plan reçoit les appuis quand le document est visible.

## 5. Relier une télécommande

Crée cinq entrées de type **Bouton**. Chaque pression physique doit produire un seul événement. Prévois un anti-rebond dans le montage ou dans Node-RED.

| Bouton | Entrée Home Assistant | Message MQTT |
|---|---|---|
| Rouge | `input_button.piko_rouge` | `rouge` |
| Jaune | `input_button.piko_jaune` | `jaune` |
| Vert | `input_button.piko_vert` | `vert` |
| Bleu | `input_button.piko_bleu` | `bleu` |
| Menu | `input_button.piko_menu` | `menu` |

Teste les cinq entrées une par une depuis un autre appareil. Choisis ensuite une seule des deux méthodes suivantes pour éviter les doubles appuis.

- **Node-RED**. Depuis un nœud d’action Home Assistant, appelle `input_button.press` en ciblant l’entrée correspondante.
- **MQTT**. Ajoute [l’automatisation fournie](../telecommande-mqtt.yaml) dans l’éditeur YAML d’une automatisation vide. Publie un seul mot en minuscules sur `piko/commande`, sans guillemets, avec la rétention désactivée. Le courtier et l’intégration MQTT doivent déjà être configurés.

Les commandes s’appliquent en direct. Elles ne sont pas rejouées à l’ouverture. Aucun micrologiciel ESP ni matériel n’est nécessaire pour jouer au toucher.

## Mise à jour et diagnostic

Conserve une exportation de la partie. Remplace les deux fichiers, mets à jour la ressource existante puis recharge toutes les cartes. Évite de charger simultanément deux versions différentes. Si la carte affiche une erreur de droits, vérifie que le compte peut appeler `input_text.set_value`. Si la carte reste blanche, vérifie que le chemin du jeu et celui du module correspondent aux fichiers installés. Un échec de synchronisation peut annuler la dernière action locale.

## Désinstallation manuelle

1. Exporte la partie dans **Profil**, vérifie le fichier JSON et sauvegarde Home Assistant.
2. Retire les cartes PikoLife des tableaux concernés. Si tu veux uniquement retirer une carte, arrête-toi ici.
3. Après avoir retiré la dernière carte, supprime la ressource `/local/piko-card.js?v=12` des ressources du tableau de bord, puis les fichiers `/config/www/piko-card.js` et `/config/www/piko.html` s’ils ne servent plus ailleurs.
4. Pour conserver la progression dans Home Assistant, garde l’entrée Texte `input_text.piko`. Supprime-la uniquement si tu souhaites aussi retirer la sauvegarde active. Retire les boutons et automatisations de télécommande uniquement s’ils sont réservés au jeu.
5. Actualise le navigateur. Pour reprendre après réinstallation, utilise **Importer** depuis l’écran d’adoption avec ton fichier JSON.
