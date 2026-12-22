# Publication

Le workflow pikolife-release.yml s’exécute quand VERSION change sur main. Avant la prochaine version, mettre à jour le jeu et ses copies, puiko/VERSION, les deux archives Windows, les empreintes des scripts HA, puiko/NOUVEAUTES.md et les noms de fichiers du workflow. Tester les deux éditions et construire le pack via python pack.py depuis puiko, puis copier le ZIP obtenu à la racine. Le fichier VERSION de la racine utilise le préfixe v. La version stable sur GitHub déclenche la notification lors du prochain contrôle.
