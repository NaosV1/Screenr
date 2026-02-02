# Screenr - Application de Capture d'Écran macOS

Application native macOS en Swift pour faire des captures d'écran avec annotation, similaire à l'outil Snipping Tool de Windows.

## Fonctionnalités

- **Raccourci clavier global** : Option + Espace (⌥ + Space)
- **Sélection de zone** : Glisser-déposer pour sélectionner la zone à capturer
- **Redimensionnement** : Poignées de redimensionnement aux 8 coins/bords
- **Outils d'annotation** :
  - Flèche
  - Dessin libre (crayon)
  - Rectangle
  - Ligne
- **Palette de couleurs** : Rouge, Jaune, Vert, Bleu, Noir
- **Copie directe** : Cmd+C pour copier dans le presse-papiers
- **Annuler/Refaire** : Cmd+Z / Cmd+Shift+Z

## Prérequis

- macOS 13.0 (Ventura) ou supérieur
- Xcode 15.0 ou supérieur (pour compiler)

## Installation

### Compilation depuis les sources

1. Cloner ou télécharger ce dépôt
2. Ouvrir le terminal et naviguer vers le dossier du projet
3. Compiler l'application :

```bash
cd Screenr
xcodebuild -project Screenr.xcodeproj -scheme Screenr -configuration Release build
```

4. L'application compilée se trouve dans :
```
build/Release/Screenr.app
```

5. Copier l'application dans le dossier Applications :
```bash
cp -R build/Release/Screenr.app /Applications/
```

### Compilation avec Xcode (interface graphique)

1. Ouvrir `Screenr/Screenr.xcodeproj` dans Xcode
2. Sélectionner le schéma "Screenr" et "My Mac" comme destination
3. Aller dans Product > Archive
4. Exporter l'application

## Configuration et Permissions

Lors du premier lancement, Screenr demande les permissions suivantes :

### Permission d'enregistrement d'écran (obligatoire)

1. Aller dans **Réglages Système** > **Confidentialité et sécurité** > **Enregistrement d'écran**
2. Activer **Screenr**
3. Redémarrer l'application

### Permission d'accessibilité (pour le raccourci clavier)

1. Aller dans **Réglages Système** > **Confidentialité et sécurité** > **Accessibilité**
2. Activer **Screenr**

## Utilisation

1. Lancer **Screenr** (une icône de caméra apparaît dans la barre de menu)
2. Appuyer sur **Option + Espace** (⌥ + Space)
3. L'écran devient sombre avec un overlay semi-transparent
4. Glisser-déposer pour sélectionner la zone à capturer
5. Redimensionner si nécessaire avec les poignées
6. Utiliser les outils d'annotation :
   - Cliquer sur un outil (flèche, crayon, rectangle, ligne)
   - Choisir une couleur
   - Dessiner sur la capture
7. Appuyer sur **Cmd+C** ou cliquer sur "Copier" pour copier dans le presse-papiers
8. Appuyer sur **ESC** pour annuler
9. Coller (Cmd+V) dans n'importe quelle application (Preview, Keynote, etc.)

## Raccourcis clavier

| Raccourci | Action |
|-----------|--------|
| ⌥ + Space | Déclencher une nouvelle capture |
| Cmd+C | Copier et fermer |
| ESC | Annuler et fermer |
| Cmd+Z | Annuler dernière annotation |
| Cmd+Shift+Z | Refaire annotation |

## Architecture

```
Screenr/
├── Screenr/
│   ├── App/
│   │   ├── main.swift              # Point d'entrée
│   │   ├── AppDelegate.swift       # Gestion app et raccourcis
│   │   └── Info.plist              # Configuration et permissions
│   ├── Capture/
│   │   ├── CaptureOverlayWindow.swift  # Fenêtre overlay
│   │   ├── CaptureView.swift           # Vue de sélection
│   │   └── ScreenCapture.swift         # Capture d'écran
│   ├── Annotation/
│   │   ├── AnnotationToolbar.swift     # Barre d'outils
│   │   └── DrawingCanvas.swift         # Canvas de dessin
│   ├── Models/
│   │   ├── SelectionRect.swift         # Zone sélectionnée
│   │   └── Annotation.swift            # Annotations
│   └── Utilities/
│       ├── HotKeyManager.swift         # Raccourcis clavier
│       ├── ClipboardManager.swift      # Presse-papiers
│       └── ImageProcessor.swift        # Traitement d'images
```

## Limitations connues

- L'API `CGWindowListCreateImage` est dépréciée sur les nouvelles versions de macOS. Une version future pourrait utiliser ScreenCaptureKit pour une meilleure compatibilité.
- Le raccourci Option+Espace peut entrer en conflit avec d'autres applications (Spotlight, Alfred, etc.)
- Multi-écran : la capture fonctionne mais l'interface peut nécessiter des ajustements

## Développement futur

- [ ] Support de ScreenCaptureKit pour macOS 12.3+
- [ ] Personnalisation du raccourci clavier
- [ ] Sauvegarde automatique des captures
- [ ] Historique des captures
- [ ] Annotations texte
- [ ] Flou/Pixelation pour cacher des informations sensibles
- [ ] Export en différents formats (PNG, JPG, PDF)

## Licence

Ce projet est un exemple de code open-source. Libre de l'utiliser, modifier et distribuer.

## Dépannage

### L'application ne se lance pas

- Vérifier les permissions dans Réglages Système
- Vérifier que macOS est à jour (13.0+)
- Essayer de recompiler l'application

### Le raccourci clavier ne fonctionne pas

- Vérifier la permission Accessibilité dans Réglages Système
- Vérifier qu'aucune autre application n'utilise Option+Espace
- Redémarrer l'application

### L'écran capturé est noir

- Vérifier la permission Enregistrement d'écran dans Réglages Système
- Redémarrer l'application après avoir accordé la permission
- Sur certaines versions de macOS, il faut redémarrer complètement le système

### L'annotation ne fonctionne pas

- S'assurer d'avoir bien sélectionné une zone avant d'annoter
- Vérifier qu'un outil est sélectionné dans la barre d'outils
- Essayer de fermer et rouvrir l'overlay

## Contact et Contribution

Pour signaler un bug ou proposer une amélioration, veuillez créer une issue sur le dépôt GitHub du projet.
