# Sahra — billetterie d'événements (mini-projet Flutter)

Sahra (سهرة, « la soirée ») permet de découvrir des concerts, festivals, pièces de
théâtre, matchs et conférences en Tunisie, de réserver ses billets en payant par
Stripe (mode test) ou Konnect (sandbox), puis de présenter son QR code à l'entrée,
même sans réseau. L'application est disponible en français, anglais et arabe (RTL),
en thème clair ou sombre.

- Projet Firebase : `sahra-events-8g0t` (Firestore en `europe-west1`)
- Flutter 3.35 / Dart 3.9, Android (minSdk 24) et iOS 15+
- Backend : Cloud Functions 2e génération (Node 22) dans `functions/`

## Correspondance avec le cahier des charges

| Exigence | Où la trouver |
| --- | --- |
| **Cloud Firestore** | `users`, `events`, `bookings`, `transactions`, `users/{uid}/notifications` ; repositories dans `lib/services/*_repository.dart` ; règles `firestore.rules`, index `firestore.indexes.json` |
| **Auth e-mail / mot de passe** | `lib/services/auth_service.dart`, écrans `lib/screens/auth/` (connexion, inscription, mot de passe oublié) |
| **Google Sign-In** | `AuthService.signInWithGoogle` (google_sign_in 7 + `GoogleAuthProvider.credential`) |
| **Formulaires validés** | `Form` + `TextFormField` + `lib/core/utils/validators.dart` : connexion, inscription (robustesse du mot de passe, conditions via `FormField<bool>`), mot de passe oublié, réservation (type de billet, quantité, titulaire), profil (liste déroulante validée), formulaire organisateur (FR/EN/AR, date, prix, capacités, URL), saisie de l'assistant. Chiffres arabes acceptés et convertis, champ téléphone commun (`lib/core/widgets/phone_field.dart`), défilement jusqu'au premier champ en erreur |
| **Push premier plan / arrière-plan** | `lib/services/notification_service.dart` (`onMessage` + flutter_local_notifications, `onBackgroundMessage` dans `main.dart`) |
| **Appui → écran concerné** | `onMessageOpenedApp`, `getInitialMessage` et réponse de notification locale : ouvre le billet (`data.bookingId`), s'il appartient au compte connecté ; les notifications affichées sont retirées à la déconnexion |
| **Push déclenchée par une action** | Réservation confirmée → trigger `onBookingStatusChanged` (`functions/src/index.js`) → FCM ; aussi annulation, rappel la veille, bouton « notification de test » (fonction `testPush`) |
| **Multilingue + RTL** | `lib/l10n/app_{fr,en,ar}.arb` (395 clés), `LocaleProvider`, sélecteur dans l'onboarding, la connexion, le Drawer et les paramètres ; RTL automatique en arabe, marges directionnelles. Titres, descriptions et villes suivent la langue ; le nom du lieu est affiché tel que l'organisateur l'a saisi |
| **Thème clair / sombre conservé** | `ThemeProvider` + SharedPreferences, bouton soleil / lune dans les barres d'applications, interrupteur dans le Drawer, choix dans les paramètres |
| **Drawer** | `lib/screens/shell/app_drawer.dart` |
| **BottomNavigationBar** | `lib/screens/shell/main_shell.dart` (Explorer, Billets, Assistant, Profil) |
| **TabBar** | Mes billets (À venir / Passés / Annulés), espace organisateur (Événements / Réservations), formulaire d'événement (FR / EN / AR) |
| **10 écrans minimum** | 23 écrans : splash, onboarding, connexion, inscription, mot de passe oublié, explorer, détail d'événement, artiste, réservation, paiement, paiement Konnect, confirmation, mes billets, billet, assistant, profil, modifier le profil, paramètres, notifications, favoris, paiements, espace organisateur, formulaire d'événement |
| **Animations** | `Hero` (affiches liste → détail, billet, logo splash → connexion), `AnimatedContainer` (puces de catégories, favoris, étapes et options de réservation, jauge du mot de passe, points de l'onboarding, titre en cours d'écoute), `AnimatedOpacity` (titre de la barre repliée, textes de l'onboarding, slogan, aperçu d'image, billet confirmé), `AnimatedAlign` + `AnimatedOpacity` (bandeau hors ligne), Lottie (`assets/lottie/`, générées par script) |
| **Gestion d'état** | Provider (`lib/providers/`) : thème, langue, connectivité, auth, catalogue, favoris, billets, notifications, assistant |
| **Navigation avancée** | Routes nommées (`lib/core/routing/routes.dart`, `app_router.dart`), arguments typés (`route_args.dart`), navigation imbriquée : un `Navigator` par onglet avec son `HeroController` ; retour Android géré par la coquille (Drawer, page de l'onglet, retour à Explorer, sortie avec l'aperçu du retour prédictif) |
| **API REST + FutureBuilder + ListView.builder** | dio : Open-Meteo (météo du jour J, `FutureBuilder` dans le détail), Deezer (`ArtistScreen` : `FutureBuilder` + `ListView.builder` des titres avec extraits audio), notre API Cloud Functions (paiement) |
| **Chargement et erreurs** | `CircularProgressIndicator` (boutons, listes, météo), `SnackBar` typés (`showAppSnackBar`), `EmptyState` / `ErrorState` avec Lottie et bouton « Réessayer », messages d'erreur traduits (`error_messages.dart`) |
| **Publicités (identifiants de test)** | Bannière adaptative en bas d'Explorer ; interstitielle avant « Voir mes billets » après une réservation, au retour de la fiche d'un événement (une fiche sur trois, au plus toutes les 2 minutes) et à la demande dans Paramètres → « Voir une publicité interstitielle de test », sans paiement ni backend (`lib/services/ad_service.dart`) |
| **Bonus : paiement en ligne** | Panier (type + quantité) → paiement Stripe PaymentSheet ou Konnect WebView → confirmation ; chaque transaction (réussie, échouée, remboursée) est écrite dans `transactions` par les Cloud Functions et listée dans « Mes paiements » |
| **Bonus : IA / ML** | Assistant Gemini (appelé par la Cloud Function `assistant`, qui garde la clé) qui ne recommande que des événements du catalogue (cartes cliquables), avec les dates, prix et places du moment + recommandations « Pour vous » calculées sur le téléphone (filtrage par contenu, similarité cosinus, `recommendation_service.dart`) |
| **Bonus : base locale hors ligne** | sqflite (`lib/services/local_db.dart`) : catalogue en cache, favoris (prix et places rafraîchis à chaque synchronisation), billets et QR codes disponibles sans réseau, retirés du téléphone à la déconnexion |

## Architecture

```
lib/
  core/        config, thème « Sidi Bou Saïd la nuit », routes, validateurs, widgets communs
  l10n/        fichiers ARB et code généré (FR / EN / AR)
  models/      Event, Booking, PaymentTransaction, AppUser, AppNotification…
  services/    Firebase, SQLite, API REST (dio), paiement, notifications, publicités, IA
  providers/   état de l'application (Provider)
  screens/     un dossier par fonctionnalité
functions/     Cloud Functions : API Express, push de test, triggers (notification, événement modifié), tâche planifiée
assets/        animations Lottie, événements de démonstration
```

Parcours de paiement : l'application n'envoie jamais de montant. Elle appelle
`POST /bookings/checkout` ; la Cloud Function lit le prix dans Firestore, crée la
réservation `pending`, la transaction et le paiement (PaymentIntent Stripe ou paiement
Konnect). Après le paiement, `POST /bookings/{id}/confirm` vérifie le statut auprès
de la passerelle, décompte les places dans une transaction Firestore et passe la
réservation en `confirmed`, ce qui déclenche la notification push. Les règles
Firestore interdisent au client d'écrire dans `bookings` et `transactions`.
Une réservation non payée n'expire qu'après vérification auprès de la passerelle :
un paiement abouti est confirmé (ou remboursé s'il n'y a plus de place), même s'il
arrive après l'abandon ou l'expiration.
Si la vérification échoue après le paiement (réseau, délai, passerelle injoignable),
l'application ne relance jamais de second paiement : elle garde la réservation, même
si l'écran est fermé, et propose « Vérifier le paiement », aussi disponible sur un
billet « En attente ». Le serveur s'en assure aussi : avant de créer une réservation, il
vérifie les paiements en attente du même utilisateur pour le même événement. Un paiement
abouti donne son billet, un lien Konnect encore ouvert (15 minutes) est repris tel quel,
une tentative non payée est abandonnée.

Clés : seule la clé publiable Stripe (`pk_test_…`) est dans l'application, injectée
au build. Les clés secrètes Stripe et Konnect sont des secrets Cloud Functions ; le
code refuse toute clé qui n'est pas de test ou de sandbox.

## Mise en route

### 1. Console Firebase (une fois)

Projet : https://console.firebase.google.com/project/sahra-events-8g0t

1. **Authentication → Commencer**, puis activer **Adresse e-mail/Mot de passe** et **Google**.
2. Régénérer la configuration (ajoute les identifiants OAuth Google) :
   ```bash
   flutterfire configure --project=sahra-events-8g0t --platforms=android,ios --android-package-name=tn.sahra --ios-bundle-id=tn.sahra --out=lib/firebase_options.dart --yes
   ```
   Sur iOS, ajouter ensuite le `REVERSED_CLIENT_ID` de `ios/Runner/GoogleService-Info.plist`
   dans `CFBundleURLTypes` de `ios/Runner/Info.plist` (exigé par Google Sign-In).
3. Chaque membre de l'équipe ajoute l'empreinte SHA-1 de sa clé de debug
   (`keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android`)
   dans Paramètres du projet → Application Android. Celle de ce Mac est déjà enregistrée.
4. **Passer au forfait Blaze** (Cloud Functions ; le quota gratuit suffit au projet). Fait le
   25 décembre 2026.
5. iOS uniquement : téléverser une clé APNs (compte Apple Developer payant) dans
   Paramètres → Cloud Messaging.

### 2. Clés (paiement en mode test uniquement)

- Stripe : tableau de bord en mode test → Développeurs → Clés API (`pk_test_…`, `sk_test_…`).
- Konnect : compte sur https://dashboard.sandbox.konnect.network → clé API et identifiant de wallet.
- Gemini (assistant) : https://aistudio.google.com → **Get API key**.

Les clés secrètes vont sur le serveur, jamais dans l'application ni dans Git :

```bash
firebase functions:secrets:set STRIPE_SECRET_KEY
firebase functions:secrets:set KONNECT_API_KEY
firebase functions:secrets:set GEMINI_API_KEY
cp functions/.env.example functions/.env    # puis renseigner KONNECT_WALLET_ID
```

Sur `sahra-events-8g0t`, Stripe et Gemini sont configurés. Konnect attend encore sa clé et
son wallet : d'ici là, l'application répond « Ce moyen de paiement n'est pas encore
configuré ».

Si un service n'est pas utilisé, donner la valeur `none` à son secret : l'API répondra
« non configuré » au lieu d'échouer au déploiement. Après un changement de clé, redéployer
les fonctions (étape 3).

La clé publiable Stripe (`pk_test_…`) est publique par nature : celle du projet est dans
`lib/core/config/app_config.dart`. Pour utiliser un autre compte Stripe, copier
`config/dev.example.json` vers `config/dev.json`, y mettre la clé, puis lancer
l'application avec `--dart-define-from-file=config/dev.json`.

### 3. Déployer le backend

```bash
cd functions && npm install && cd ..
firebase deploy --only functions,firestore
```

Fonctions déployées (région `europe-west1`) :

| Fonction | Rôle |
| --- | --- |
| `api` | API REST de paiement et de réservation (`/bookings/…`, webhook Konnect) |
| `testPush` | notification de test : `POST https://europe-west1-sahra-events-8g0t.cloudfunctions.net/testPush`, au plus une demande toutes les 30 s par utilisateur (sinon 429) |
| `assistant` | réponses de Gemini en flux (`POST /`) : lit le catalogue dans Firestore, ajoute les consignes et la clé ; 100 questions par jour et par compte |
| `onBookingStatusChanged` | push « réservation confirmée / annulée » |
| `onEventUpdated` | recopie la nouvelle date (et le lieu, le titre, l'affiche) dans les réservations en cours ; le rappel repart si la date change |
| `bookingMaintenance` | toutes les heures : rappels de la veille, expiration des réservations non payées après vérification auprès de Stripe ou Konnect |

Les fonctions exigent le forfait Blaze. Fonctions, règles et index sont déployés sur
`sahra-events-8g0t` depuis le 25 décembre 2026.

### 4. Lancer l'application

```bash
flutter pub get
flutter run
```

Aucune option n'est nécessaire : le bouton Run de l'IDE convient aussi.

### 5. Devenir organisateur et remplir le catalogue

Créer un compte dans l'application, puis dans la console Firestore ouvrir
`users/{votre uid}` et remplacer `role: "user"` par `role: "admin"`. Le menu
« Espace organisateur » apparaît. Le bouton « Importer les événements de démo » (icône
en haut de cet écran) demande une confirmation, puis :

- crée les événements de démo absents du catalogue (15 au total) ;
- donne une nouvelle date à ceux qui sont passés, sans toucher aux places vendues ; les
  billets déjà achetés suivent cette date (fonction `onEventUpdated`) ;
- ne change ni les événements de démo encore à venir, ni ceux créés par un organisateur.

Les dates vont de 2 à 40 jours après l'import, à l'heure de Tunis.

**Refaire cet import la veille de la soutenance** : un événement passé n'apparaît plus
dans Explorer. Au 25 décembre 2026, les 15 événements de `sahra-events-8g0t` sont à venir,
du 27 décembre au 21 janvier.

Deux comptes de démonstration existent, un client et un organisateur ; leurs identifiants
sont dans `config/comptes-demo.json` (ignoré par git, à ne pas publier).

Pour ajouter d'autres événements, utiliser le formulaire de l'espace organisateur. À la
main dans la console Firestore, respecter ces types (elle propose `string` par défaut) :

| Champ de `events/{id}` | Type |
| --- | --- |
| `title`, `description` | map de string : `fr` (obligatoire), `en`, `ar` |
| `category` | string : `concert`, `festival`, `theatre`, `sport`, `conference` ou `comedy` |
| `startDate` | timestamp ; sans ce champ, l'événement n'est pas lu |
| `city`, `venue`, `organizer`, `artist`, `imageUrl` (https) | string |
| `latitude`, `longitude` | number |
| `tickets` | map : `standard` (obligatoire) et `vip`, chacun avec `price` (number), `capacity` et `sold` (nombres entiers) |
| `featured` | boolean |
| `tags` | array de string |

Un document dont le prix ou le nombre de places est illisible est ignoré par
l'application, sans bloquer le reste du catalogue.

### Développer sans Blaze : émulateurs Firebase

Auth, Firestore et Functions tournent en local (Java 21 requis, par exemple celui
d'Android Studio). Depuis la racine du projet, dans deux terminaux :

```bash
firebase emulators:start --only auth,firestore,functions --import=./emulator-data.local --export-on-exit
flutter run --dart-define=USE_EMULATORS=true
```

Comptes, rôles et événements sont enregistrés dans `emulator-data.local/` (ignoré par
git) à l'arrêt des émulateurs, puis rechargés au lancement suivant. L'arrêt doit être
propre : un seul Ctrl-C, puis attendre la fin de l'export. Si le terminal est fermé, les
changements de la session sont perdus. Au premier lancement, le dossier n'existe pas
encore et `--import` est ignoré.

Les émulateurs ne contiennent pas les données de `sahra-events-8g0t`. La première fois :

1. créer un compte dans l'application ;
2. ouvrir http://localhost:4000/firestore et passer `role` à `"admin"` dans
   `users/{uid}` (la console Firebase ne montre que la production) ;
3. Espace organisateur → « Importer les événements de démo ».

L'assistant fonctionne aussi avec les émulateurs : la fonction locale appelle le vrai
Gemini avec la clé `GEMINI_API_KEY` de `functions/.secret.local`.

L'émulateur Android joint la machine via `10.0.2.2` (HTTP autorisé en debug
seulement). Les secrets locaux des fonctions se placent dans `functions/.secret.local`.
L'application appelle alors `http://<hôte>:5001/sahra-events-8g0t/europe-west1/api` et
`…/europe-west1/testPush` et `…/europe-west1/assistant` (adresses modifiables avec
`--dart-define=API_BASE_URL=…`, `TEST_PUSH_URL=…` et `ASSISTANT_URL=…`).

## Scénario de démonstration

La veille : réimporter les événements de démo (étape 5 de la mise en route) et poser une
question à l'assistant pour vérifier qu'il répond.

1. Premier lancement : splash animé, onboarding, choix de l'arabe (interface RTL),
   retour au français, bascule du thème puis redémarrage (thème et langue conservés).
2. Inscription avec des champs invalides (messages), puis compte créé ; connexion Google.
3. Explorer : recherche, catégories, carte « billet » → détail (Hero, météo Open-Meteo),
   fiche artiste Deezer avec extraits audio.
4. Réservation de 2 billets → paiement Stripe avec la carte `4242 4242 4242 4242`
   (date future, CVC 123) ou Konnect sandbox → confirmation animée → notification push
   « Réservation confirmée » → appui : le billet s'ouvre.
5. « Voir mes billets » : publicité interstitielle de test, puis TabBar des billets.
   Sans paiement (fonctions non déployées) : Paramètres → « Voir une publicité
   interstitielle de test », qui marche sans backend.
6. Mode avion : bandeau hors ligne, billets et QR code toujours visibles, redémarrage
   à froid avec le catalogue issu de SQLite.
7. Paramètres → notification de test (« notification programmée »), passer l'app en
   arrière-plan dans les 5 secondes, appuyer sur la notification. Une demande toutes les
   30 secondes au plus ; si aucun appareil n'est enregistré, l'écran le signale.
8. Assistant : « Un concert à moins de 50 DT » → réponse Gemini avec cartes cliquables ;
   section « Pour vous » sur l'accueil.
9. Espace organisateur : créer un événement (formulaire FR / EN / AR validé), voir les
   réservations ; « Mes paiements » liste chaque transaction.

## Répartition proposée (4 étudiants)

| Étudiant | Fonctionnalités à présenter |
| --- | --- |
| 1 — Comptes et sécurité | Firebase Auth (e-mail, Google), formulaires et validateurs, profil, règles Firestore |
| 2 — Catalogue et navigation | Routes nommées et arguments, navigation imbriquée, Explorer, détail, animations (Hero, AnimatedContainer, AnimatedOpacity, Lottie), API REST Open-Meteo et Deezer |
| 3 — Réservation et paiement | Parcours panier → paiement → confirmation, Stripe et Konnect, Cloud Functions, transactions, notifications push |
| 4 — Expérience et bonus | Multilingue et RTL, thème persistant, publicités, assistant IA et recommandations, mode hors ligne (sqflite), espace organisateur |

À trois, fusionner les rôles 1 et 4 (ou répartir le rôle 4 entre les autres).

## Tests

```bash
flutter test               # 112 tests : formulaires et validateurs, modèles, catalogue et import de démo, recherche et villes, assistant, recommandations, parcours et erreurs de paiement, publicités, session (inscription, compte, favoris, billets hors ligne), affichage (heure de Tunis, sens d'écriture), mise en page
cd functions && npm test   # 23 tests : assistant (consignes, flux de Gemini, limite du jour), panier, montants, paiements en attente (Stripe et Konnect), push (langue, heure de Tunis), dates d'événement, jetons FCM, push de test
```

## Notes techniques

- Les paquets Firebase sont sur la famille 4.x (firebase_core 4.13.0), testée avec
  Flutter 3.35 ; la famille 5.x cible une chaîne d'outils plus récente.
- `android/build.gradle.kts` compile les plugins contre l'API 36 : sur ce Mac, la
  plateforme Android 34 du SDK est incomplète et faisait échouer la compilation.
- iOS : Xcode 27 exige une cible iOS 15 minimum (projet Runner et `post_install` du
  Podfile). CocoaPods doit tourner en UTF-8 : `export LANG=en_US.UTF-8` avant `pod install`.
- iOS 27 exige le cycle de vie UIScene pour une application compilée avec son SDK (sinon
  elle ne démarre pas). Flutter 3.35 ne le met pas en place seul : la scène est déclarée
  par `UIApplicationSceneManifest` dans `ios/Runner/Info.plist`, et les plugins sont
  enregistrés au tout début du lancement dans `ios/Runner/AppDelegate.swift`. À conserver.
- Notifications push : à présenter sur Android. Sur iOS, elles exigent une clé APNs et
  n'ont pas été essayées.
- Stripe ne gère pas le dinar : en mode test, la fonction débite l'équivalent en euros
  (`EUR_TO_TND`, 3,4 par défaut). Konnect débite en dinars (millimes).
- Les réservations non payées expirent après une heure (tâche `bookingMaintenance`),
  qui envoie aussi un rappel la veille de l'événement. Avant d'expirer, la tâche
  interroge la passerelle (le PaymentIntent Stripe est d'abord annulé) : si le paiement
  a abouti, la réservation est confirmée ; si la passerelle ne répond pas, elle réessaie
  au passage suivant, 24 fois au plus.
- Si l'organisateur change la date d'un événement, `onEventUpdated` met à jour les
  billets ; l'annulation (24 h avant) se calcule sur la date actuelle de l'événement.
- Les images de démonstration proviennent d'Unsplash ; les événements sont fictifs.
- Émulateur Android : après une mise en veille du Mac ou un changement de Wi-Fi, il peut
  perdre son DNS (« Impossible de se connecter » partout, `ping` vers un nom échoue alors
  que `ping 8.8.8.8` répond). Redémarrer l'émulateur (Device Manager → Cold Boot) suffit.
