# Widgets Windows 10 et 11 x64

Extrais complètement le pack. Ferme les fenêtres et les icônes de jeu près de l'horloge. Exporte chaque animal avant une mise à jour.

1. Choisis Puiko-Classique ou Puiko-Plus.
2. Lance Installer.cmd dans le dossier choisi. Le script télécharge les composants WebView2 depuis NuGet, compile le widget avec .NET Framework puis crée un raccourci Bureau. Internet est nécessaire pour l'installation. .NET Framework 4.8 et Microsoft Edge WebView2 Runtime doivent être présents.
3. Vérifie le prénom, l'âge et les accessoires. La mise à jour de Classic réutilise le dossier PikoLifeWidget et le profil de l'ancien widget. Puiko+ utilise PuikoPlusWidget et un profil séparé. Pour y amener une copie de Classic, utilise le JSON de l'animal.

Les deux éditions peuvent cohabiter. Le navigateur Windows et le widget ont chacun leur stockage. Les données de la carte Home Assistant n'arrivent pas automatiquement dans le widget.

Les vérifications de version sont intégrées. Le bouton GitHub ouvre les publications dans le navigateur. Pour mettre à jour le widget, ferme-le et relance l'installateur de la même édition depuis la nouvelle archive. Le programme conserve le dossier Profil et une copie du jeu précédent, piko.html.bak.

Pour retirer un widget, ferme-le et retire son raccourci Bureau. Conserve une copie de son dossier sous %LOCALAPPDATA% avant de le supprimer. La suppression du profil efface ses sauvegardes locales.
