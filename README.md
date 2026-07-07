# Mes Notes — Projet Semaine 6

Application mobile de gestion de notes développée avec **Flutter** et **SQLite**.

## Fonctionnalités

- **Inscription** : création de compte (nom, prénom, email, mot de passe)
- **Connexion** : authentification par email et mot de passe
- **Liste des notes** : affichage des notes stockées localement
- **Ajout** : création d'une nouvelle note via le champ en haut de l'écran
- **Modification** : dialogue modal pour éditer une note existante
- **Suppression** : suppression d'une note via l'icône poubelle
- **Gestion d'erreurs** : messages clairs en cas d'échec

---

## Instructions d'installation

### 1. Prérequis

Avant de lancer l'application, assurez-vous d'avoir installé :

| Outil | Version minimale | Lien |
|-------|------------------|------|
| Flutter SDK | 3.12+ | https://docs.flutter.dev/get-started/install |
| Dart | Inclus avec Flutter | — |
| Android Studio (ou VS Code + extensions Flutter/Dart) | Récente | https://developer.android.com/studio |
| Git | Recommandé | https://git-scm.com |

Pour un **appareil Android physique** :
- Activer le **mode développeur**
- Activer le **débogage USB**
- Sur Xiaomi / Redmi / POCO : activer aussi **Installation via USB**

Pour un **émulateur** :
- Créer un appareil virtuel (AVD) depuis Android Studio → Device Manager

### 2. Vérifier l'environnement Flutter

Ouvrez un terminal et exécutez :

```bash
flutter doctor
```

Corrigez les éventuels problèmes signalés (licences Android, SDK manquant, etc.) avant de continuer.

### 3. Récupérer le projet

Placez-vous dans le dossier du projet :

```bash
cd chemin/vers/projet_s6
```

### 4. Installer les dépendances

```bash
flutter pub get
```

Cette commande télécharge les packages nécessaires (`sqflite`, `path`, etc.).

### 5. Lancer l'application

**Sur un appareil connecté ou un émulateur démarré :**

```bash
flutter devices
flutter run
```

**Sur un appareil précis (si plusieurs sont détectés) :**

```bash
flutter run -d <identifiant_appareil>
```

**En mode release (optionnel, plus rapide sur téléphone) :**

```bash
flutter run --release
```

### 6. Compiler un fichier APK (Android)

Pour générer un fichier installable sur Android :

```bash
flutter build apk --release
```

Le fichier se trouve ici :
`build/app/outputs/flutter-apk/app-release.apk`

---

## Instructions d'utilisation

### Démarrage de l'application

Au lancement, l'écran **« Mes Notes »** s'affiche. C'est l'écran de connexion.

### Créer un compte (Inscription)

1. Appuyez sur le bouton **Inscription**
2. Remplissez le formulaire :
   - **Nom**
   - **Prénom**
   - **Email** (format valide, ex. `marie.dupont@email.com`)
   - **Mot de passe** (4 caractères minimum)
   - **Confirmer le mot de passe** (doit être identique)
3. Appuyez sur **S'inscrire**
4. Un message confirme l'inscription réussie
5. Vous êtes redirigé vers l'écran de connexion

> Si l'email existe déjà, un message d'erreur s'affiche. Utilisez un autre email ou connectez-vous.

### Se connecter

1. Saisissez votre **email** et votre **mot de passe**
2. Appuyez sur **Connexion**
3. En cas d'identifiants incorrects, un message d'erreur rouge apparaît sous le formulaire
4. Après une connexion réussie, vous accédez à la **liste des notes**

#### Compte de démonstration (pré-installé)

| Champ | Valeur |
|-------|--------|
| Email | `daniel@example.com` |
| Mot de passe | `1234` |

Ce compte donne accès à 4 notes d'exemple déjà présentes dans l'application.

### Gérer les notes

#### Ajouter une note

1. Dans le champ **« Ajouter une note »**, saisissez votre texte
2. Appuyez sur l'icône **+** (ou validez avec Entrée sur le clavier)
3. La note apparaît immédiatement dans la liste et est enregistrée en base SQLite

#### Modifier une note

1. Appuyez sur l'icône **crayon** à droite de la note
2. Le dialogue **« Modifier la note »** s'ouvre
3. Modifiez le texte
4. Appuyez sur **Enregistrer** pour sauvegarder, ou **Annuler** pour abandonner

#### Supprimer une note

1. Appuyez sur l'icône **poubelle** à droite de la note
2. La note est supprimée de la liste et de la base de données

### Se déconnecter

Appuyez sur la **flèche retour** (←) en haut à gauche de l'écran « Liste des notes ».  
Vous êtes renvoyé à l'écran de connexion.

---

## Parcours utilisateur résumé

```
Connexion ──(Inscription)──> Créer un compte ──> Retour connexion
     │
     └──(Connexion réussie)──> Liste des notes
                                    │
                    ┌───────────────┼───────────────┐
                    │               │               │
                 Ajouter        Modifier        Supprimer
                    │               │               │
                    └───────────────┴───────────────┘
                                    │
                         (Flèche retour) ──> Connexion
```

---

## Dépannage

| Problème | Solution |
|----------|----------|
| `flutter` non reconnu | Ajoutez Flutter au PATH système |
| Aucun appareil détecté | Vérifiez le câble USB, le débogage USB, ou démarrez un émulateur |
| `INSTALL_FAILED_USER_RESTRICTED` | Activez **Installation via USB** (Xiaomi/Redmi) et validez la popup sur le téléphone |
| Erreur après mise à jour de la base | Désinstallez l'app puis relancez `flutter run` |
| L'app ne se met pas à jour | Faites un **hot restart** (`R` dans le terminal) ou relancez `flutter run` |

---

## Structure du projet

```
lib/
├── main.dart                 # Point d'entrée de l'application
├── app_theme.dart            # Couleurs (bleu nuit)
├── models/
│   ├── note.dart             # Modèle de données Note
│   └── user.dart             # Modèle de données User
├── database/
│   └── database_helper.dart  # Gestion SQLite (users + notes)
└── screens/
    ├── login_screen.dart     # Écran de connexion
    ├── register_screen.dart  # Écran d'inscription
    └── notes_screen.dart     # Écran liste / CRUD des notes

wireframes/                   # Maquettes UI (livraison projet)
├── README.md
├── 01_connexion.svg
├── 02_todo_list.svg
└── 03_modifier_note.svg
```

## Base de données

SQLite via le package `sqflite`. Deux tables :

- **users** : `id`, `nom`, `prenom`, `email`, `password`
- **notes** : `id` (auto-incrémenté), `content`

Les notes d'exemple sont insérées automatiquement à la première création de la base.

## Choix techniques

- **SQLite local** : persistance des données sans connexion réseau
- **Singleton DatabaseHelper** : une seule instance de connexion à la base
- **Material Design 3** : interface cohérente avec les maquettes
- **Validation des formulaires** : contrôle des champs avant connexion ou ajout

## Éco-conception

- Pas de requêtes réseau inutiles
- Base de données légère et locale
- Interface simple sans animations coûteuses
