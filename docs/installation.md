[Accueil](../README.md) · [Home Assistant](domotique.md)

# Installer et conserver sa partie

## Jouer sur le Web

[Ouvrir PikoLife en ligne](https://pikolife.atomicporpoise64.chatgpt.site) sur ordinateur, téléphone ou tablette. Choisis un animal ou clique sur **Importer** pour reprendre un fichier JSON. La partie reste dans ce navigateur sur cet appareil. Si WebGL est indisponible au démarrage, le jeu passe au rendu logiciel. Les animations peuvent alors être moins fluides.

## Widget Windows

[Télécharger le widget Windows V12 · ZIP](https://github.com/Inter-Raptor/PikoLife/raw/refs/heads/main/windows/PikoLife-Widget-Windows-v12.zip)

1. Sur Windows 10 ou 11 x64, fais un clic droit sur le ZIP puis choisis **Extraire tout**.
2. Ouvre le dossier **Widget** et double-clique sur **Installer.cmd**. Garde tous les fichiers ensemble. Internet est nécessaire pendant cette étape.
3. Lance ensuite **PikoLife Widget** depuis le Bureau. Le jeu fonctionne hors connexion. Pour reprendre une partie, sélectionne **Importer** sur l’écran d’adoption.

Le programme d’installation non signé télécharge les composants Microsoft WebView2 depuis NuGet et compile le fichier **Widget.cs** avec .NET Framework 4.8. Il crée `%LOCALAPPDATA%\PikoLifeWidget\PikoLife.exe` et un raccourci. Si le moteur manque, installe [WebView2 Runtime Evergreen x64](https://developer.microsoft.com/microsoft-edge/webview2/).

| Commande | Effet |
|---|---|
| Glisser le titre PikoLife | Déplacer le widget |
| − et + | Réduire ou agrandir le jeu |
| ◇ ou ◆ | Activer ou désactiver le premier plan. Le losange est doré quand il est actif. |
| — | Masquer près de l’horloge. Clique sur l’icône pour revenir. |
| Clic droit sur le titre ou l’icône | Recentrer la fenêtre ou quitter |
| × | Fermer en mémorisant la taille et la position |

Le widget est une fenêtre flottante. Dans **Profil**, choisis le format carré, paysage ou portrait. Le mode automatique du widget utilise le carré.

**Démarrage avec Windows.** Fais **Windows + R**, saisis `shell:startup` puis copie le raccourci du Bureau dans ce dossier. Retire cette copie pour désactiver le démarrage automatique.

**Sauvegarde.** Le widget, le navigateur et Home Assistant conservent des parties indépendantes. Pour changer de support, utilise **Menu → Profil → Exporter**, vérifie le fichier JSON et importe-le sur le support de destination. Les modifications suivantes restent propres à chaque copie.

**Mise à jour et désinstallation.** Exporte ta partie puis quitte le widget avec la croix. Pour une mise à jour, relance le nouvel installateur. Pour désinstaller, retire les raccourcis et ouvre `%LOCALAPPDATA%` avec **Windows + R**. Supprimer le dossier `PikoLifeWidget` efface aussi la sauvegarde locale. Conserve le sous-dossier `Profil` si tu souhaites la garder. Laisse le moteur partagé WebView2 installé.

## Fichier autonome

Télécharge et extrais le dépôt. Ouvre **piko.html** dans Chrome, Edge ou un autre navigateur récent. Un aperçu de pièce jointe peut bloquer JavaScript. Dans ce cas, enregistre le fichier puis ouvre-le dans le navigateur. Aucun paquet à compiler. Le son commence après une interaction et se coupe dans **Profil → Sons**.

**index.html** sert de présentation. **Piko-Calendrier-v12.html** est un guide séparé. Aucun des deux ne lit la progression du joueur.

## Lanceur Edge classique

Place [le lanceur](../Piko-Windows.cmd) et [le jeu](../piko.html) ensemble puis double-clique sur le lanceur. Il cherche Edge, copie le jeu dans `%LOCALAPPDATA%\Piko\piko.html` et demande une fenêtre de 520 × 560 pixels. Crée un raccourci vers le lanceur si tu veux l’ouvrir depuis le bureau. Sans Edge ou si la copie échoue, il tente d’ouvrir le fichier source dans le navigateur par défaut. Cette fenêtre reste une application Web, sans intégration au panneau Widgets de Windows ni fonction « toujours au-dessus ».

## Serveur Web

Dépose le contenu du dépôt sur un hébergement statique conservant les chemins. La page d’accueil est `index.html` et le jeu s’ouvre sur `piko.html`. Pour servir seulement le jeu, le fichier autonome suffit. Aucune base de données distante n’est incluse.

| Adresse relative | Affichage |
|---|---|
| `piko.html?format=1:1` | Carré |
| `piko.html?format=1:2` | Portrait |
| `piko.html?format=2:1` | Paysage |
| `piko.html?format=auto` | Selon la fenêtre |

Le mode automatique passe en paysage si la largeur dépasse 1,52 fois la hauteur, et en portrait dans le cas inverse. Le paramètre de l’adresse reprend la priorité à chaque chargement.

## Transférer une partie ou mettre à jour

1. Dans l’ancien jeu, va dans **Menu → Profil → Exporter** et conserve le JSON dans un dossier privé. Il contient le prénom et la progression.
2. Ferme les onglets qui utilisent encore l’ancienne version. Dépose la nouvelle version au même endroit.
3. Si la partie ne réapparaît pas, utilise **Importer** sur l’écran d’adoption ou dans Profil. Vérifie le prénom et les jours, puis confirme avec le vert. Le rouge annule. Le sélecteur de fichiers de l’appareil s’ouvre en dehors du jeu.
4. Vérifie **Détails**, les objets et le jardin, puis ferme et rouvre le jeu avant de supprimer une copie.

La sauvegarde locale dépend du navigateur et du profil. En HTTP, les pages d’une même origine utilisent la même clé. Pour les fichiers locaux, la gestion dépend aussi du navigateur et du chemin. Changer d’appareil, vider les données ou quitter une session privée peut rendre la partie inaccessible. Une sauvegarde Home Assistant est distincte de celle du navigateur autonome.

## Dépannage

| Symptôme | Vérification |
|---|---|
| Du code apparaît | Télécharge le fichier HTML et ouvre-le hors de la page GitHub. |
| Le décor apparaît sans animal | Actualise la page. La version Web et le widget passent au rendu logiciel si WebGL est indisponible au démarrage. |
| Impossible de soigner | Traite les colis, réveille l’animal si nécessaire et attends 1,35 s entre les actions. |
| J’ai perdu mes essais | Les essais sont temporaires. Reviens en mode développeur pour les reproduire. |
| Le stockage est bloqué | Exporte avant de fermer, puis utilise un profil autorisant le stockage local. |
| La carte attend la connexion | Vérifie l’entité, sa longueur maximale et les chemins dans le [guide domotique](domotique.md). |
