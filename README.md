![PikoLife, les douze îles — un chaton, un dinosaure et un capybara](images/piko.png)

# PikoLife · Les douze îles

**[🎮 Jouer en ligne](https://pikolife.atomicporpoise64.chatgpt.site) · [🪟 Télécharger le widget Windows](https://github.com/Inter-Raptor/PikoLife/raw/refs/heads/main/windows/PikoLife-Widget-Windows-v13.zip) · [🏠 Installer sur Home Assistant](#home-assistant-os)**

**Un animal en 3D à retrouver chaque jour sur le Web, sur le Bureau Windows ou dans Home Assistant.**

Choisis un dinosaure, un chaton ou un capybara. Donne-lui un prénom et installe sa première plante. Au fil des soins, ton animal grandit, reçoit des colis et découvre de nouvelles îles. Au bout de 365 journées de soins, tu peux rester avec lui ou accueillir la génération suivante.

<p align="center">
  <a href="https://pikolife.atomicporpoise64.chatgpt.site"><img src="images/PikoLife.gif" width="420" alt="Piko fait coucou et tourne sur lui-même. Cliquer pour jouer à PikoLife."></a>
</p>

[Installation](docs/installation.md) · [Guide du jeu](docs/jeu.md) · [Home Assistant et télécommande](docs/domotique.md) · [Documentation technique](docs/technique.md)

## Nouveautés de la V13

**[Mettre à jour une installation existante](MISE-A-JOUR.md)** · [Télécharger le HTML](https://github.com/Inter-Raptor/PikoLife/releases/latest/download/piko.html) · [Carte HACS indépendante](https://github.com/Inter-Raptor/PikoLife-Card)

Choisis un drapeau à l’adoption ou utilise le bouton rouge pour parcourir les langues. Tu peux aussi changer de langue en cours de partie sans perdre ta progression. Les soins, les collections, les mini-jeux et les messages sont traduits. Un point rouge sur Menu signale une nouvelle version si la vérification quotidienne est activée.

| Langue | Changer de langue | Vérifier la version |
|---|---|---|
| 🇫🇷 Français | Menu → Profil → Langue | Profil → Mises à jour |
| 🇬🇧 English | Menu → Profile → Language | Profile → Updates |
| 🇪🇸 Español | Menú → Perfil → Idioma | Perfil → Actualizaciones |
| 🇩🇪 Deutsch | Menü → Profil → Sprache | Profil → Updates |

### Mettre à jour le tableau de bord installé par SSH

1. Dans le jeu, ouvre **Menu → Profil → Exporter** et garde le fichier JSON. Ferme les onglets du jeu.
2. Dans Home Assistant, ouvre **Terminal & SSH**. Colle cette commande sur une seule ligne et appuie sur Entrée.

```sh
curl -fsSL https://raw.githubusercontent.com/Inter-Raptor/PikoLife/main/ha/update.sh -o /tmp/piko-update.sh && sh /tmp/piko-update.sh
```

3. Ouvre PikoLife et fais **Ctrl + F5**. Dans **Menu → Profil → Mises à jour**, vérifie que la version est **13.0.0**. Ton animal et ta progression doivent toujours être là.

**Le profil affiche encore les sept boutons de la V12 ?** Relance la commande ci-dessus, même si le terminal indique déjà V13. Elle corrige aussi l’adresse du jeu dans la tuile. Dans Chrome sous Windows, appuie sur **F12**, fais un clic droit sur la flèche d’actualisation, puis choisis **Vider le cache et effectuer une actualisation forcée**. Referme les outils avec **F12**. Inutile de redémarrer Home Assistant ou de réinitialiser ton animal.

**Autres installations** · [Windows, Web et HTML](MISE-A-JOUR.md) · [Mise à jour par HACS](https://github.com/Inter-Raptor/PikoLife-Card#installation-avec-hacs)

## Jouer sur le Web ou sur Windows

**[Jouer dans le navigateur](https://pikolife.atomicporpoise64.chatgpt.site)** sur ordinateur, tablette ou téléphone. Aucune installation nécessaire. Si WebGL ne démarre pas, le jeu utilise automatiquement un rendu logiciel.

**[Télécharger le widget Windows V13](https://github.com/Inter-Raptor/PikoLife/raw/refs/heads/main/windows/PikoLife-Widget-Windows-v13.zip)** pour Windows 10 et 11 x64. Choisis **Extraire tout**, ouvre **Widget** puis double-clique sur **Installer.cmd**. Internet est nécessaire à l’installation. Le raccourci **PikoLife Widget** permet ensuite de jouer hors ligne.

Déplace la fenêtre par son titre, règle sa taille avec **− / +** et clique sur le losange pour la garder au premier plan. Le trait la masque près de l’horloge. [Installation, démarrage automatique et retrait](docs/installation.md#widget-windows) · [Code du widget](windows/)

**Ta partie reste sur le support utilisé.** Pour passer du Web à Windows ou à Home Assistant, choisis **Menu → Profil → Exporter**, puis **Importer** sur l’écran d’adoption. Les copies évoluent séparément. Exporte avant d’effacer les données du navigateur ou de désinstaller le widget.

## Home Assistant OS

[Installer PikoLife en une commande](ha/README.md) depuis Terminal & SSH. Le script ajoute un tableau de bord dédié avec une seule carte, crée la sauvegarde et propose un redémarrage après vérification. La [méthode manuelle](docs/domotique.md) reste disponible.

[Ajouter une carte à ton tableau de bord](#tableau-de-bord-personnel) · [Retirer la carte, masquer le raccourci ou désinstaller](#retirer-pikolife)

### Première installation avec Terminal & SSH

Si PikoLife fonctionne déjà dans la barre latérale, passe directement au [tableau de bord personnel](#tableau-de-bord-personnel).

1. Sauvegarde Home Assistant. Si tu as déjà une partie, exporte-la depuis **Profil**. Vérifie que le chemin `piko-life` et l’entité `input_text.pikolife_save` sont libres.
2. Ouvre **Terminal & SSH** dans Home Assistant OS. Consulte le [script](ha/install.sh), puis colle cette commande sur une seule ligne.

```sh
curl -fsSL https://raw.githubusercontent.com/Inter-Raptor/PikoLife/main/ha/install.sh -o /tmp/piko.sh && sh /tmp/piko.sh
```

3. Avant de valider, vérifie que la ligne commence par `curl` et finit par `piko.sh`. Si le collage ajoute des caractères comme `^[[200~` ou un `~` final, annule avec **Ctrl+C** et recommence.
4. Attends les deux contrôles de configuration. Quand le script propose le redémarrage, tape **o** puis **Entrée**. Les automatisations seront brièvement interrompues. Pour reporter le redémarrage, appuie simplement sur **Entrée**.
5. Après le redémarrage, actualise la page et ouvre **PikoLife** dans la barre latérale (`/piko-life/jeu`). Adopte un animal ou utilise **Importer** sur l’écran de choix pour reprendre une partie exportée.

## Tableau de bord personnel

Après l’installation par commande, tu peux jouer directement au milieu de tes autres cartes. Le tableau dédié est géré en YAML. Tu n’as rien à y copier et aucune installation à relancer.

1. Ouvre ton **tableau de bord personnel** et sélectionne la vue souhaitée.
2. Clique sur le **crayon** en haut à droite, puis sur **Ajouter une carte** ou sur le **+** de la section.
3. Choisis **Manuel** en bas de la liste des cartes. Évite la carte standard « Tuile ».
4. Remplace le contenu de l’éditeur de cette carte par **un seul** des blocs ci-dessous.
5. Clique sur **Enregistrer**, puis **Terminer**. Pour changer le format plus tard, modifie uniquement la ligne `format` de la carte.

> Si tu as installé les fichiers à la main, utilise le [YAML de l’installation manuelle](docs/domotique.md#3-ajouter-le-module-et-la-carte). Cette variante utilise `custom:piko-card` et `input_text.piko`.

#### Carré · 1:1

```yaml
type: custom:pikolife-auto-card
entity: input_text.pikolife_save
format: "1:1"
telecommande: false
```

#### Paysage · 2:1

```yaml
type: custom:pikolife-auto-card
entity: input_text.pikolife_save
format: "2:1"
telecommande: false
```

#### Portrait · 1:2

```yaml
type: custom:pikolife-auto-card
entity: input_text.pikolife_save
format: "1:2"
telecommande: false
```

#### Automatique

```yaml
type: custom:pikolife-auto-card
entity: input_text.pikolife_save
format: "auto"
telecommande: false
```

En mode automatique, la **largeur de la carte** détermine le format. Sous 340 px, le jeu passe en portrait. De 340 à 719 px, il reste carré. À partir de 720 px, il passe en paysage.

### Vérifier que les deux vues partagent la partie

Fais un soin dans le tableau dédié, puis ouvre la carte personnelle. Vérifie le prénom, le niveau et les jauges. Si ton animal dort, tu dois retrouver sa sieste en cours avec le temps restant mis à jour.

Chaque carte peut avoir son propre format. Garde la même entité `input_text.pikolife_save` pour retrouver le même animal. Évite de jouer en même temps sur deux écrans, car la dernière sauvegarde remplace la précédente. Si tu as configuré une [télécommande physique](docs/domotique.md#5-relier-une-télécommande), active `telecommande: true` sur un seul écran récepteur.

**Erreur de configuration au premier démarrage ?** Attends une minute puis actualise avec **Ctrl+F5** sur PC. Si l’erreur persiste, vérifie le type de carte et l’entité correspondant à ta méthode d’installation, puis consulte les journaux de Home Assistant.

## Retirer PikoLife

### Supprimer seulement la carte personnelle

Ouvre le tableau personnel, clique sur le **crayon**, puis sur **⋮** de la carte PikoLife → **Supprimer**. Confirme et termine la modification. Le tableau dédié et la partie restent disponibles. Tu peux remettre la carte à tout moment avec [le même YAML](#tableau-de-bord-personnel).

### Masquer le raccourci et garder la carte

Après une installation par commande, ouvre le fichier indiqué dans `pikolife-backup-…/package-path.txt`, à partir du dossier de configuration. Dans le bloc `piko-life`, remplace `show_in_sidebar: true` par `show_in_sidebar: false`. Lance `ha core check` dans **Terminal & SSH**. Si le contrôle réussit, lance `ha core restart` et actualise la page. Le lien disparaît de la barre latérale pour tous les utilisateurs. La carte et l’adresse `/piko-life/jeu` restent utilisables. Remets `true` pour réafficher le lien.

### Désinstaller le jeu installé par commande

1. **Exporte ta partie depuis Profil** et vérifie que le fichier JSON est bien téléchargé. Sauvegarde aussi Home Assistant. Le retrait du package enlève l’entité qui conserve la progression.
2. Retire les cartes personnelles comme indiqué plus haut. Désactive les automatisations dédiées à la télécommande si tu les as créées.
3. Dans le dossier de configuration (`/config` ou `/homeassistant`), consulte `pikolife-backup-…/package-path.txt` pour identifier le fichier installé. Suis uniquement le cas correspondant.

| Chemin indiqué | Modification à faire |
| --- | --- |
| `pikolife_auto/package.yaml` | Dans `configuration.yaml`, retire uniquement la ligne `pikolife_auto: !include pikolife_auto/package.yaml`. Retire les clés parentes ajoutées par le script uniquement si elles sont désormais vides. |
| Un dossier de packages contenant `pikolife_auto.yaml` | Déplace ce seul fichier hors du dossier inclus. Conserve la directive d’inclusion et les autres packages. |

4. Lance `ha core check`. **En cas d’erreur, ne redémarre pas.** Annule la modification de l’étape 3 et vérifie à nouveau. Si le contrôle réussit, lance `ha core restart`.
5. Après le redémarrage, actualise la page. Une fois le retrait confirmé, tu peux supprimer les fichiers du jeu dans `pikolife_auto/` et `www/pikolife-v12/`. Conserve tes sauvegardes en lieu privé. Ne remplace pas toute ta configuration par une ancienne copie.

Pour une installation manuelle, suis [la procédure de retrait manuel](docs/domotique.md#désinstallation-manuelle).

## Jouer en deux minutes

1. [Télécharge PikoLife en ZIP](https://github.com/Inter-Raptor/PikoLife/archive/refs/heads/main.zip) puis extrais l’archive.
2. Ouvre **piko.html** dans un navigateur récent. Sous Windows, **Piko-Windows.cmd** ouvre aussi le jeu dans une fenêtre indépendante.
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
| Web | [Jouer en ligne](https://pikolife.atomicporpoise64.chatgpt.site) | Navigateur et appareil utilisés |
| Widget Windows | [Installer le widget](https://github.com/Inter-Raptor/PikoLife/raw/refs/heads/main/windows/PikoLife-Widget-Windows-v13.zip) | Profil local du widget |
| Lanceur Edge | [Piko-Windows.cmd](Piko-Windows.cmd) à côté du jeu | Profil du navigateur utilisé |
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

