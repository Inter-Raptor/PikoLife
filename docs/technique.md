[Accueil](../README.md) · [Installation](installation.md) · [Carte et télécommande](domotique.md)

# Architecture de PikoLife V12

Le fichier [piko.html](../piko.html) réunit la structure de l’écran, les styles, le moteur Three.js r160, les vignettes WebP et le code du jeu. Il n’y a ni compilation ni serveur de progression à lancer. Pour lire le code, cherche les noms ci-dessous plutôt que de développer la ligne minifiée de Three.js.

## Organisation du dépôt

| Chemin | Usage |
|---|---|
| `piko.html` | Jeu autonome, également chargé par la carte |
| `piko-card.js` | Élément personnalisé, communication avec Home Assistant |
| `carte.yaml` et `telecommande-mqtt.yaml` | Exemples pour une carte réceptrice et une automatisation |
| `Piko-Windows.cmd` | Copie locale et lancement sous Windows |
| `index.html` | Présentation interactive, galerie et comparaison des âges |
| `Piko-Calendrier-v12.html` | Calendrier filtrable et imprimable |
| `images/` | Captures de jeu, planches et portraits |
| `donnees/` | Tables CSV en UTF-8 séparées par un point-virgule |
| `docs/` | Guides Markdown pour GitHub |

## Fonctions et responsabilités

| Fonctions ou constantes | Comportement |
|---|---|
| `fitPiko`, `newFormat` | Choisissent la géométrie, mettent à l’échelle la console de 480 × 480, 480 × 960 ou 960 × 480 et préviennent la carte. |
| `press`, `input10`, `gameInput`, `mailAction` | Distribuent les touches selon la priorité profil, mini-jeu, colis, accueil, navigation. Les indices 0 à 4 suivent l’ordre rouge, jaune, vert, bleu, noir. |
| `go`, `grid`, `options`, `choose`, `applyItem` | Filtrent les éléments accessibles et appliquent le choix. L’indice zéro retire un équipement. La position des rubriques Cou et Dos dans le menu diffère de leur ordre interne. |
| `page`, `beginName`, `typeKey`, `finishName`, `display10` | Pilotent l’adoption, la saisie, le profil, les confirmations et la relève. |
| `draw`, `progress`, `show3`, `detailView` | Actualisent jauges, textes et boutons sur action et à chaque seconde. Le rendu WebGL possède sa propre boucle. |
| `values`, `hydrate` | Recalculent les jauges depuis le dernier instant sauvegardé. Le temps de repos est borné par la fin prévue de la sieste. |
| `care`, `credit`, `resetDay`, `water` | Vérifient les conditions, appliquent les effets, attribuent les XP et limitent les soins comptabilisés et l’arrosage. |
| `catalog`, `when`, `unlocked` | Associent catégorie et index au seuil de jours. Les anciennes acquisitions et la relève peuvent ouvrir un élément avant ce seuil. |
| `deliveries`, `deliveryList`, `opened`, `updateMail` | Trient les récompenses par jour, catégorie et index. La file reprend après la dernière étape sauvegardée. |
| `week`, `stage`, `capAge` | Calculent la semaine et l’intitulé d’âge. Semaine = minimum de 52 et de la partie entière des jours divisés par 7. Le stade de palette est la partie entière de semaine × 15 / 52. |
| `landscape`, `season`, `decor` | Appliquent les couleurs de l’île et les effets temporaires de la date locale. |
| `group`, `ball`, `box`, `cone`, `ring`, `line` | Construisent les formes 3D à partir de primitives et de courbes. |
| `model`, `species`, `gardening` | Créent les objets et plantes à la demande. L’échelle de la plante vaut 0,29 + 0,032 × niveau. |
| `grow`, `appearance`, `petShape`, `capShape` | Ajustent la géométrie, le pelage, les couleurs et les points d’attache. |
| `pickRoutine`, `life`, `frame` | Sélectionnent les gestes selon les besoins et le contexte, animent les articulations et rendent la scène. Les quatre gestes récents sont écartés du tirage. |
| `beginGame`, `nextRound`, `tickGame`, `result`, `endGame` | Enchaînent trois manches, la phase d’observation en mémoire et les retours de score de 820 ms. |
| `note` | Produit les sons avec Web Audio, sans piste à télécharger. |
| `devToggle`, `adjust` | Isolent les essais dans une copie en mémoire. Les modifications de la partie normale reçues pendant l’essai actualisent la partie à restaurer. |
| `encode`, `decode`, `read`, `save`, `exportPet` | Sérialisent, contrôlent et transportent la partie. Le mode TEST coupe les écritures. |

## Temps et progression

L’horloge du jeu utilise les millisecondes de l’appareil. Un changement manuel d’heure peut donc affecter les besoins. Une journée de soins est une date locale, sans délai glissant de 24 h. Les changements de date réinitialisent le masque quotidien. Les arrosages ont leur propre date.

Le calendrier n’est pas tiré au hasard. Pour un emplacement interne s et un élément i numéroté à partir de 1, les accessoires et jouets utilisent la partie entière de 2 × (i − 1) puissance 1,73 + 2 × s, sauf la première entrée de chaque liste. Celle-ci est gratuite à l’adoption, sauf le premier sac à J1. Les lieux utilisent 30 × (i − 1). Les plantes utilisent l’arrondi de 1,95 × (i − 1) puissance 1,73. Les compagnons ont vingt seuils explicites de J2 à J364. Les [valeurs calculées](../donnees/collection.csv) donnent le résultat exact.

## Sauvegarde

Dans un navigateur autonome, la clé de partie est `piko-v1`. Les préférences son et format ont leurs propres clés. Le fichier exporté conserve le numéro de format **10**, même en V12. Il contient les champs `jeu`, `version` et `partie`. Le jeu vérifie la taille du fichier, le format, la structure des jauges et les bornes des nombres. Les champs absents du tableau compact sont représentés par des valeurs nulles.

| Champs successifs après le préfixe 10 | Sens |
|---|---|
| t, v, xp, sleep | Instant du dernier soin, faim/énergie/propreté/joie, expérience et fin prévue de la sieste |
| legacy, n, h, m, d | Ancienne progression, jours validés, hydratation, masque quotidien et date locale |
| b, e, l, p | Anciens achats, sélections tête/yeux/dos/cou/compagnon, lieu et plante |
| g, w | Vingt niveaux en base 36 et dernier jour d’arrosage |
| q, j | Étapes de colis traitées et jouet actif |
| demo, z | Compteur de colis fictifs et semaine d’essai |
| a, name, gen, stay | Animal 0 à 2, prénom, génération et choix de rester |

Les cinq premiers bits de m mémorisent les soins crédités. Le bit de valeur 32 signale une journée terminée. Pour q, une valeur impaire indique un colis ouvert. Une paire d’étapes achève la livraison. La relève garde les plantes et lieux, rend toute la collection accessible, et recommence les besoins et la croissance. Avant une opération de remplacement, une copie de secours locale peut être écrite. La restauration par l’interface utilise un fichier exporté.

## Contrat de la carte

La carte charge `/local/piko.html?v=12&format=…#ha`. Les deux pages vérifient l’origine et la fenêtre partenaire. Les messages ne sont acceptés que dans ce cadre.

| Sens | Données | Réaction |
|---|---|---|
| Jeu vers carte | pikoReady | Envoi du format et de l’état initial |
| Carte vers jeu | state, dark, error | Lecture de la partie, nuit Home Assistant et message de synchronisation |
| Jeu vers carte | piko | Chaîne compacte de 255 caractères maximum vers input_text.set_value |
| Carte vers jeu | key3 | Une touche de 0 à 4 quand l’horodatage d’un bouton change |
| Dans les deux sens | format10 | Synchronisation du rapport largeur/hauteur |

L’entrée Texte est partagée sans verrouillage. Deux écritures simultanées ne sont pas fusionnées. Pour tester une évolution du format, utiliser une entité de test distincte et une copie de sauvegarde. Ne jamais déposer une partie réelle dans un dépôt public.

## Vérifications conseillées après modification

1. Vérifier adoption, renommage accentué, réouverture et aller-retour JSON.
2. Tester une sieste avec une horloge simulée et vérifier la reprise après le réveil.
3. Vérifier J2 avec trois colis, puis recharger après l’ouverture du deuxième.
4. Traverser S0 à S52 sur les trois animaux et tester la plante au niveau 30.
5. Contrôler le format dans chaque menu, les cinq touches, les jeux, la fête et la relève.
6. Sur Home Assistant, vérifier lecture et écriture depuis deux cartes, puis les cinq boutons sur un seul récepteur.
