![PikoLife, les douze îles — un chaton, un dinosaure et un capybara](images/piko.png)

# PikoLife · Les douze îles

**Un animal en 3D à retrouver chaque jour, dans ton navigateur ou sur ton tableau de bord Home Assistant.**

Choisis un dinosaure, un chaton ou un capybara. Donne-lui un prénom et installe sa première plante. Au fil des soins, ton animal grandit, reçoit des colis et découvre de nouvelles îles. Au bout de 365 journées de soins, tu peux rester avec lui ou accueillir la génération suivante.

[Installation](docs/installation.md) · [Guide du jeu](docs/jeu.md) · [Home Assistant et télécommande](docs/domotique.md) · [Documentation technique](docs/technique.md)

## Home Assistant OS

[Installer PikoLife en une commande](ha/README.md) depuis Terminal & SSH. Le script ajoute un tableau de bord dédié avec une seule carte, crée la sauvegarde et propose un redémarrage après vérification. La [méthode manuelle](docs/domotique.md) reste disponible.

## Jouer en deux minutes

1. [Télécharge PikoLife en ZIP](https://github.com/Inter-Raptor/PikoLife/archive/refs/heads/main.zip) puis extrais l’archive.
2. Ouvre **piko.html** dans un navigateur avec WebGL. Sous Windows, **Piko-Windows.cmd** ouvre aussi le jeu dans une fenêtre indépendante.
3. Choisis ton animal avec le jaune et le bleu. Appuie sur le vert pour le nommer, puis valide avec **OK**.

Le fichier du jeu contient la 3D, les animations, les sons et les menus. Le jeu local fonctionne hors ligne. Garde le même navigateur et le même emplacement. Avant de déplacer le jeu, utilise **Menu → Profil → Exporter**.

| Les besoins et les cinq boutons | Le menu | Le clavier intégré |
|---|---|---|
| ![Accueil](images/accueil.png) | ![Menu](images/menu.png) | ![Clavier](images/clavier.png) |

## Une journée sur l’île

Le matin, le bouton rouge sert le repas et donne à boire. Si la faim ou la soif est sous 95 %, ce soin compte. Un câlin en touchant l’animal éveillé peut compléter la journée. Quand tu lui donnes un bain, le vert arrose aussi la plante. Le soir, le jaune lance la sieste. Tu peux fermer la fenêtre pendant qu’il dort.

| Repère | Ce qui se passe |
|---|---|
| 2 soins différents et valides | Une journée validée, au maximum une par date locale |
| 7 journées validées | Une évolution, même si les jours ne se suivent pas |
| 30 arrosages | Une plante atteint sa taille maximale |
| 364 journées | 52ᵉ évolution et dernier colis de la première génération |
| 365 journées | Fête et choix de la relève |

**Une absence ne retire aucun jour acquis.** Les besoins continuent d’évoluer selon le temps réel. Le jeu n’avance pas tout seul dans le calendrier des récompenses.

![Mochi sur une carte horizontale avec ses cinq jauges](images/paysage.png)

## Choisir son écran

| Support | Point de départ | Sauvegarde |
|---|---|---|
| Navigateur, PC ou tablette | [piko.html](piko.html) après téléchargement | Navigateur et origine du jeu |
| Fenêtre Windows | [Piko-Windows.cmd](Piko-Windows.cmd) à côté du jeu | Profil du navigateur utilisé |
| Carte Home Assistant | [Guide pas à pas](docs/domotique.md) | Entrée Texte partagée |
| Télécommande à cinq boutons | [Exemple MQTT](telecommande-mqtt.yaml) | Pilote la carte réceptrice |

Les formats carré, portrait et paysage conservent les commandes dans la carte. En automatique, le jeu adapte la disposition à l’espace disponible.

## Explorer les collections

**Attention aux surprises.** Les pages suivantes révèlent les récompenses, les apparences et la fin. Dans le jeu classique, seuls les éléments déjà disponibles apparaissent.

- [Galerie illustrée des 152 éléments](docs/galerie.md) · 6 au départ et 146 à débloquer.
- [Croissance des trois animaux](docs/evolution.md) · tableaux et portraits de l’adoption à la semaine 52.
- [Calendrier des 365 journées](docs/calendrier.md) · colis, souvenirs et évolutions.
- [Les 20 jouets et leurs règles](docs/jeux.md) · cinq jeux et quatre difficultés.
- [Jardin et saisons](docs/jardin.md) · les 20 plantes et les fêtes du calendrier réel.
- [Fin de l’année et essais](docs/releve.md) · tester les apparences sans toucher à la partie.

Après extraction, ouvre **index.html** pour parcourir la présentation interactive et **Piko-Calendrier-v12.html** pour chercher un objet et calculer le prochain colis. Les pages Markdown ci-dessus se lisent directement sur GitHub.

## Ressources du projet

Le [guide technique](docs/technique.md) décrit les fonctions du fichier autonome, la structure des sauvegardes et les messages entre la carte et le jeu. Les [données de progression](donnees/) sont également disponibles en CSV.

Version 12 en français. Le moteur Three.js r160 et sa notice MIT sont intégrés dans le fichier du jeu. Les captures et les portraits proviennent de cette version.
