[Accueil](../README.md) · [Home Assistant](domotique.md)

# Installer et conserver sa partie

## Fichier autonome

Télécharge et extrais le dépôt. Ouvre **piko.html** dans Chrome, Edge ou un autre navigateur compatible WebGL. Un aperçu de pièce jointe peut bloquer JavaScript. Dans ce cas, enregistre le fichier puis ouvre-le dans le navigateur. Aucun paquet à compiler. Le son commence après une interaction et se coupe dans **Profil → Sons**.

**index.html** sert de présentation. **Piko-Calendrier-v12.html** est un guide séparé. Aucun des deux ne lit la progression du joueur.

## Fenêtre Windows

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
| Le décor apparaît sans animal | Vérifie WebGL, l’accélération graphique et la console du navigateur. |
| Impossible de soigner | Traite les colis, réveille l’animal si nécessaire et attends 1,35 s entre les actions. |
| J’ai perdu mes essais | Les essais sont temporaires. Reviens en mode développeur pour les reproduire. |
| Le stockage est bloqué | Exporte avant de fermer, puis utilise un profil autorisant le stockage local. |
| La carte attend la connexion | Vérifie l’entité, sa longueur maximale et les chemins dans le [guide domotique](domotique.md). |
