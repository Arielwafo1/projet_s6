# Wireframes UI — Mes Notes

Ce dossier contient les maquettes fil de fer (wireframes) de l'application **Mes Notes**, réalisées lors de la phase de conception (Semaine 6).

## Objectif

Définir la structure, la navigation et les éléments interactifs de l'application avant l'implémentation Flutter, conformément aux spécifications du projet.

## Parcours utilisateur

```mermaid
flowchart LR
    A[Écran Connexion] -->|Identifiants valides| B[To do list]
    A -->|Identifiants invalides| A
    B -->|Bouton +| B
    B -->|Icône crayon| C[Dialogue Modifier]
    C -->|Enregistrer| B
    C -->|Annuler| B
    B -->|Icône poubelle| B
    B -->|Flèche retour| A
```

## Écrans

| Fichier | Écran | Fichier source Flutter |
|---------|-------|------------------------|
| `01_connexion.svg` | Connexion (Mes Notes) | `lib/screens/login_screen.dart` |
| `02_todo_list.svg` | Liste des notes | `lib/screens/notes_screen.dart` |
| `03_modifier_note.svg` | Dialogue d'édition | `lib/screens/notes_screen.dart` |

## Éléments communs

- **Barre d'application** : bleue (`#1976D2`), titre centré, texte blanc
- **Typographie** : lisible, tailles adaptées au mobile
- **Boutons** : clairement identifiables (Connexion, +, Annuler, Enregistrer)
- **Feedback** : message d'erreur visible en cas d'échec de connexion

## Cohérence implémentation / wireframes

| Wireframe | Implémentation |
|-----------|----------------|
| Champ « Nom d'utilisateur » | `TextFormField` avec validation |
| Champ « Mot de passe » | `TextFormField` masqué |
| Bouton « Connexion » | `ElevatedButton` bleu |
| Champ « Ajouter une note » + icône + | `TextField` + `IconButton` |
| Liste avec crayon / poubelle | `ListTile` + `IconButton` |
| Dialogue « Modifier la note » | `AlertDialog` |

## Palette de couleurs

| Usage | Couleur |
|-------|---------|
| Barre d'application | `#1976D2` |
| Fond écran | `#FFFFFF` |
| Texte principal | `#212121` |
| Texte secondaire / icônes | `#757575` |
| Erreur | `#C62828` |

## Consultation des wireframes

Ouvrir les fichiers `.svg` avec un navigateur web, VS Code ou tout lecteur d'images vectorielles.
