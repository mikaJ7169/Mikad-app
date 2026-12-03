# Mikadé 💚

**Votre monde à deux** : agenda commun, to-do partagée, galerie photos/vidéos, petits mots et compte à rebours avant le prochain rendez-vous. Synchronisation instantanée entre ton Samsung et son iPhone.

| Accueil (compte à rebours) | Agenda | To-do | Galerie | Petits mots |
|---|---|---|---|---|

## ✨ Fonctionnalités

- **Accueil** — compte à rebours en direct jusqu'à votre prochain moment ensemble + compteur de jours de relation
- **Agenda commun** — ajoutez vos rendez-vous, le prochain s'affiche automatiquement sur l'accueil
- **To-do à deux** — liste partagée, cases à cocher visibles en temps réel (avec qui a coché)
- **Galerie commune** — photos ET vidéos, affichage en grille dans l'onglet, plein écran, téléchargement et partage
- **Penses à moi** — petits mots prêts à envoyer + messages perso, reçus en notification même app fermée
- **Tutoriel intégré** — chaque onglet affiche son mini-tuto au premier lancement (rejouable depuis Réglages)
- **Appairage ultra simple** — un code à 6 caractères à partager, aucune inscription, aucun mot de passe

## 🚀 Installation rapide (Samsung — Android)

### Méthode 1 : télécharger l'APK (recommandée)

1. Configure Firebase une fois (guide ci-dessous, section « Configuration Firebase »)
2. Va sur la page **Releases** du dépôt GitHub : `https://github.com/mikaJ7169/Mikad-app/releases`
3. Télécharge `Mikade.apk` et installe-le (accepte « sources inconnues » si demandé)

### Méthode 2 : compiler soi-même

```bash
git clone https://github.com/mikaJ7169/Mikad-app.git
cd Mikad-app
flutter pub get
dart run flutter_launcher_icons
flutter build apk --release
# APK : build/app/outputs/flutter-apk/app-release.apk
```

### Déclencher un build automatique (crée une Release téléchargeable)

```bash
git tag v1.0.0
git push origin v1.0.0
```
→ GitHub Actions compile l'APK et le publie dans les Releases avec un lien de téléchargement.

## 📱 Installation iPhone (web-app / PWA)

Pas besoin de compte Apple Developer ni de l'App Store : Mikadé existe aussi en **web-app installable**.

1. Va sur `https://mikaj7169.github.io/Mikad-app/` depuis Safari sur l'iPhone
2. Touche le bouton **Partager** (carré avec flèche)
3. **« Sur l'écran d'accueil »** → Ajouter
4. L'icône cœur Mikadé apparaît sur l'écran d'accueil et l'app s'ouvre en plein écran, comme une vraie app 💚

⚠️ La web-app est publiée automatiquement par GitHub Actions à chaque modification du code (onglet **Actions** du dépôt, workflow « Web-app Mikadé »). Vérifie que GitHub Pages est activé : **Settings → Pages → Source : GitHub Actions**.

Note : sur la web-app, les notifications push hors ligne ne sont pas fiables (contrainte d'Apple sur iOS) — les petits mots arrivent instantanément dans l'app, mais la petite pastille de notification peut n'apparaître que lorsqu'elle ouvre Mikadé. L'APK Android, lui, reçoit bien les push.

## 🔧 Configuration Firebase (UNE fois, ~10 min)

C'est le seul prérequis. Ensuite tout est 100 % automatique pour ta copine.

1. Va sur https://console.firebase.google.com → **Ajouter un projet** → nomme-le `mikade`
2. Dans **Sécurité → Authentication** → active la méthode **Anonyme**
3. Dans **Bases de données et stockage → Firestore** → **Créer la base de données** (mode production)
4. Dans **Bases de données et stockage → Storage** → **Commencer** (mode production)
5. Dans **Paramètres du projet → Vos apps** → ajoute une app **Android** :
   - Nom de package : `com.mikade.app`
   - Télécharge `google-services.json` et remplace le fichier `android/app/google-services.json` du dépôt
6. Ajoute aussi une app **Web** (icône `</>`) puis :
   - Copie la config affichée (apiKey, appId, messagingSenderId, projectId…) dans `lib/firebase_web_config.dart` (remplace les `A_REMPLACER`)
7. Autorise le domaine de la web-app dans **Authentication → Paramètres → Domaines autorisés** : ajoute `mikaj7169.github.io`
8. Autorise Storage côté web (CORS) une seule fois, depuis ton PC avec le CLI gcloud/gsutil :
   ```bash
   echo '[{"origin":["https://mikaj7169.github.io"],"method":["GET","HEAD"],"responseHeader":["Content-Type","Access-Control-Allow-Origin"],"maxAgeSeconds":3600}]' > cors.json
   gsutil cors set cors.json gs://TON-PROJET.appspot.com
   ```
9. Publie les règles de sécurité (déjà prêtes dans `firebase/`) :
   ```bash
   npm i -g firebase-tools
     firebase login
   firebase deploy --only firestore:rules,storage
   ```
10. (Facultatif mais recommandé pour les push « penses à moi » sur Android) Déploie les Cloud Functions :
   ```bash
   cd functions && npm install && cd ..
   firebase deploy --only functions
   ```
   ⚠️ Les Cloud Functions demandent le plan Blaze (carte bancaire requise, mais ce projet reste gratuit à l'usage : quelques notifications/jour).
   Sans functions, l'app marche quand même : les petits mots arrivent instantanément dans l'app, simplement pas de push quand elle est fermée.

11. Repousse le nouveau `google-services.json` et `firebase_web_config.dart` sur GitHub :
    - Le tag `git tag v1.0.1 && git push origin v1.0.1` régénère l'APK Android
    - Chaque push sur `main` republie automatiquement la web-app iPhone

## 📲 Premier démarrage

1. Toi : ouvre Mikadé → **Créer notre espace** → entre les prénoms → tu reçois un **code à 6 caractères**
2. Elle : installe Mikadé → **Rejoindre** → entre le code → c'est fini 🎉
3. Tout ce que l'un ajoute apparaît instantanément chez l'autre.

## 🎨 Design

- **Vert foncé** (`#0B2E20`, `#143D2B`) et **blanc** en base
- **Jaune clair** (`#FDE68A`) en accent (boutons, compte à rebours, icône cœur)
- Interface Material 3, grandes cartes arrondies, pages défilantes
- Icône : cœur vert foncé sur fond jaune clair

## 🗂️ Structure du projet

```
lib/
  main.dart              # Point d'entrée, onglets + tuto
  theme.dart             # Couleurs et style Mikadé
  services/couple_service.dart   # Sync Firebase (agenda, to-do, galerie, mots)
  screens/               # pairing, home, agenda, tasks, gallery, nudges, settings
  widgets/               # tuto overlay, écran de config Firebase
android/                 # Projet Android complet (APK)
web/                     # Web-app iPhone (PWA : manifest, icônes)
functions/               # Cloud Functions (push notifications)
firebase/                # Règles de sécurité Firestore & Storage
scripts/gen_icon.py      # Régénère l'icône (cœur vert / jaune)
.github/workflows/       # Build automatique APK → Release
```

## 🔐 Vie privée

Vos données (agenda, to-do, photos, mots) ne sont visibles que par les personnes qui connaissent le code à 6 caractères. Le code n'apparaît nulle part publiquement — partage-le uniquement entre vous.
