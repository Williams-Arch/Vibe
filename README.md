# Vibe

Lecteur musical Android avec thèmes visuels immersifs.

## État actuel : phases 1 et 2
- Structure du projet, navigation (Accueil, Biblio, Recherche, Thèmes, Réglages)
- Logo néon animé et écran de démarrage
- 7 palettes de thèmes, sélection fonctionnelle dans l'onglet Thèmes
- Écran de lecture : démo visuelle, **aucun son pour l'instant**
- Bibliothèque, recherche, égaliseur : pas encore branchés

## Compiler l'APK (sans rien installer)
1. Envoyer tous ces fichiers sur GitHub (branche `main`).
2. Onglet **Actions** : le workflow « Build APK » se lance tout seul.
3. Quand il est vert, ouvrir l'exécution et télécharger **vibe-apk** en bas de la page (zip contenant `app-release.apk`).
4. Installer l'APK sur le téléphone (autoriser les sources inconnues).

## Dépendances
Phase 1 et 2 : uniquement Flutter. Les autres (lecture audio, permissions, etc.) arriveront avec leurs phases.
