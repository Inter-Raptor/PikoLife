# Puiko Classic et Puiko+ · 14.0.0

## Jouer sur PC

Extrais le dossier complet et choisis web/Puiko-Classique.html ou web/Puiko-Plus.html. Garde les deux fichiers côte à côte. Classic héberge plusieurs animaux indépendants. Puiko+ ajoute les visites, le courrier, les amis et les parties à deux. Puiko Ultimate continue à évoluer séparément sur https://github.com/Inter-Raptor/PikoUltimateHA.

## Conserver une famille existante

1. Dans l'ancien jeu, exporte chaque animal par Menu → Profil → Exporter. Note l'emplacement exact de ton ancien fichier. Un export JSON d'animal ne contient ni sa clé Internet, ni son courrier, ni ses contacts.
2. Ferme toutes les instances du jeu. Copie l'ancien HTML à part pour conserver une solution de retour.
3. Remplace l'ancien fichier par le nouveau de la même édition. Conserve exactement son nom, son dossier et le même profil du navigateur. Si ton fichier actuel s'appelle Puiko-Plus-Auto.html, utilise ce même nom. Ne vide pas les données du navigateur.
4. Vérifie le prénom, l'âge, les jauges et le code ami avant de réutiliser l'ancien fichier. Si le navigateur présente un écran d'adoption inattendu, vérifie d'abord le chemin et le profil. Le stockage des fichiers locaux peut varier selon le navigateur.
5. Pour changer d'édition, utilise Famille + → Importer un JSON. Chaque import ajoute une copie indépendante. L'animal de Classic reste disponible.

## Voir les mises à jour

Le menu Mes animaux ou Famille + contient Mises à jour. La vérification est activée par défaut, sauf préférence contraire déjà enregistrée. Elle interroge la liste des publications publiques de Inter-Raptor/PikoLife sur GitHub, au démarrage si le dernier succès remonte à au moins une heure, puis lorsque la page est visible et la vérification à nouveau due. Après une panne, le jeu réessaie sans interrompre la partie. Le bouton Vérifier force une consultation.

Une nouvelle version stable fait apparaître un avis jaune sur l'île et un point sur Menu. L'avis attend la fin d'un mini-jeu, d'une visite ou d'un colis. Voir les nouveautés ouvre GitHub. Plus tard masque cet avis pour la session de l'onglet. Le point et le menu restent disponibles. Aucun fichier n'est remplacé automatiquement. GitHub reçoit une requête Web ordinaire sans pseudo, code ami, clé ou sauvegarde. Désactive Auto pour supprimer ces vérifications.

## Protection parentale

Dans Mes animaux ou Famille +, choisis Contrôle parental. Conserve le code de 4 à 8 chiffres. La réinitialisation d'un animal, le changement de prénom, la relève et les imports passent par le code. Dans Puiko+, le code encadre l'activation d'Internet, les demandes et les acceptations d'amitié. Les icônes restent accessibles aux contacts acceptés. Les textes en ligne sont masqués dans l'interface et conservés dans le stockage. Retirer le code les rend à nouveau visibles. Le courrier local entre animaux reste libre. Le blocage reste accessible aux enfants.

Il s'agit d'une protection des commandes. Elle ne sépare pas les données des enfants comme des comptes distincts et ne protège pas contre une personne ayant accès aux fichiers, au stockage du navigateur ou aux outils techniques de Home Assistant. Pas de récupération du code dans le jeu. N'utilise pas un code bancaire.

## Internet et vie privée

La fonction Amis est facultative. Le Worker est celui déjà configuré pour Puiko+. Son adresse est intégrée. Aucun redéploiement du serveur ou changement de sa base n'est requis pour cette mise à jour. Le dossier serveur contient sa source et ses tests. Le serveur reçoit prénom de l'animal, espèce et âge, et peut lire le courrier en attente. Utilise des pseudonymes. Un code de cinq caractères sert aux demandes. Vérifie le code du correspondant avant d'accepter. La clé privée de chaque animal est dans le stockage du jeu. Une visite distante est une copie animée, sans contrôle en direct ni synchronisation de la progression du visiteur.

## Autres installations

- Home Assistant : voir home-assistant/INSTALLATION.md.
- Widget Windows : voir windows/INSTALLATION.md.
- Publication : voir PUBLICATION.md.
- Tests : voir tests/README.md.

Les nouveaux menus du jeu sont disponibles en français, anglais, espagnol et allemand. Quelques messages techniques, les instructions d'installation et les outils d'administration restent en français. Le moteur 3D intégré conserve ses mentions de licence. Le calcul du code parental utilise Web Crypto ou la bibliothèque noble-hashes fournie avec sa licence.
