# Vérifications

Dans ce dossier, avec Python 3.12, Playwright, voluptuous et Node.js 24, indique dans CHROMIUM le chemin de l'exécutable Chromium. Exécute les scripts avec Python depuis tests. Le serveur distant est remplacé par un serveur en boucle locale dans remote.py. Les captures de test vont dans /tmp.

- tests.py vérifie adoption, import, courrier, bonus, passes, jouets et changement d'animal.
- features.py simule des publications GitHub, vérifie le report de l'avis, teste le PIN et ouvre les interfaces dans les quatre langues.
- ha.py vérifie deux écrans sur un transport Home Assistant simulé.
- backend.py teste les autorisations, les révisions et le stockage avec une simulation de Home Assistant.
- remote.py relie deux profils Chromium à la version locale du Worker.
- node ../serveur/test.mjs vérifie le Worker contre SQLite en mémoire.

Les essais ne remplacent pas une installation réelle dans Home Assistant et sous Windows. Les deux sources C# ont été compilées en x64 contre les références .NET Framework 4.8 et WebView2 1.0.2903.40.
