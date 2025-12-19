# 📱 ContactTele - Gestionnaire de Contacts

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)

**ContactTele** est une application mobile moderne permettant de gérer un répertoire téléphonique personnel dans le Cloud. Chaque utilisateur dispose d'un espace sécurisé pour stocker, modifier et retrouver ses contacts depuis n'importe quel appareil Android.

---

## ✨ Fonctionnalités Principales

*   🔐 **Authentification Sécurisée** : Inscription et Connexion via Email & Mot de passe (Firebase Auth).
*   📋 **Gestion Complète (CRUD)** : Ajouter, Lire, Modifier et Supprimer des contacts.
*   🖼️ **Gestion d'Images** : Ajout de photo depuis la galerie (stockage optimisé en Base64 dans Firestore).
*   🔍 **Recherche Instantanée** : Filtrage dynamique des contacts par nom ou numéro.
*   ❤️ **Favoris** : Gestion d'une liste de contacts favoris.
*   ☁️ **Temps Réel** : Synchronisation instantanée des données grâce à Cloud Firestore.

---

## 🛠️ Architecture Technique

*   **Frontend :** Flutter (Dart)
*   **Backend :** Firebase (Serverless)
*   **State Management :** Native (`setState` + `StreamBuilder`)
*   **Base de données :** Cloud Firestore (NoSQL)
*   **Structure des données :** `users/{userId}/contacts/{contactId}`

### Packages utilisés :
*   `firebase_core`, `firebase_auth`, `cloud_firestore`
*   `image_picker` (Galerie)
*   `cupertino_icons`

---

## 📸 Captures d'écran

| Login | Accueil | Ajout | Détails |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/login.png" width="200"/> | <img src="screenshots/home.png" width="200"/> | <img src="screenshots/add.png" width="200"/> | <img src="screenshots/details.png" width="200"/> |

*(Note : Ajoute tes images dans un dossier `screenshots` à la racine de ton projet)*

---

## 🚀 Installation et Lancement

1.  **Cloner le projet**
    ```bash
    git clone https://github.com/TON_NOM_UTILISATEUR/ContactTele.git
    ```

2.  **Installer les dépendances**
    ```bash
    cd ContactTele
    flutter pub get
    ```

3.  **Configuration Firebase**
    *   Ce projet nécessite un fichier `google-services.json`.
    *   Placez votre fichier dans `android/app/google-services.json`.

4.  **Lancer l'application**
    ```bash
    flutter run
    ```

---

## 👤 Auteurs

Projet réalisé dans le cadre du module **Programmation Mobile** à l'**EMSI**.

*   **Rida MANFALOUTI**
*   **Akram EL MASFIOUI**
*   **Jalal Mellouk**

---