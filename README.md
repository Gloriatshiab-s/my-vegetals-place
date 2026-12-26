# My Vegetals Place

Frontend Flutter mobile first pour une plateforme agricole et marketplace C2C basée à Kinshasa.

## Lancement

Créez une fois `gemini.secrets.json` à partir du modèle :

```powershell
Copy-Item gemini.secrets.json.example gemini.secrets.json
```

Remplacez ensuite la valeur de `GEMINI_API_KEY` dans `gemini.secrets.json` par
votre clé. Ce fichier est ignoré par Git. Dans VS Code, lancez l'application
avec **F5** et la configuration « My Vegetals Place » : la clé sera chargée
automatiquement, sans la ressaisir.

En ligne de commande, utilisez :

```bash
flutter pub get
flutter run --dart-define-from-file=gemini.secrets.json
```

Une clé intégrée au code ou à une application distribuée peut être extraite.
Pour une mise en production, faites transiter les appels Gemini par un serveur
qui protège la clé.

## Icône et écran de démarrage

Le logo officiel génère l’icône installée sur Android, iOS, Web, Windows et
macOS, ainsi que l’écran de démarrage Android, iOS et Web. Pour régénérer ces
ressources après un changement du logo :

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

L'IA Gemini est utilisée pour :
- **Assistant IA** : chat conversationnel + diagnostic feuilles
- **Détail parcelle** : diagnostic selon les mesures affichées de la parcelle
- **Plantation** : conseils adaptés à la parcelle
- **Journal jardin** : recommandations hebdomadaires
- **Marché** : synthèse de description à la vente

## Assistant et météo

Les discussions de l'assistant sont séparées par fil et chaque réponse Gemini
reçoit l'historique du fil actif. L'assistant reçoit aussi la date et l'heure de
Kinshasa, la saison calculée depuis cette date et le dernier relevé météo.

La météo de Kinshasa (température, humidité relative de l'air et précipitations
d'hier) vient d'Open-Meteo et est actualisée toutes les 30 minutes. L'humidité
de l'air ne remplace pas une mesure d'humidité du sol : aucun flux de capteurs
IoT réel n'est connecté actuellement. Les discussions sont gardées en mémoire
pendant la session. Les données de cultures, appareils et offres restent des
données de démonstration et ne sont pas synchronisées avec des sources
congolaises en temps réel.

## Profil local et données

À la première ouverture, l’application demande le nom, le téléphone et la
commune, puis permet de choisir si l’on souhaite recevoir des notifications.
Ce parcours crée un profil local, sans mot de passe ni authentification en
ligne.

Sur Android, iOS et macOS, le profil et les préférences sont enregistrés dans
une base SQLite sur l’appareil. Les anciennes données de profil et de
préférences stockées avec `SharedPreferences` sont migrées vers SQLite. Le Web,
Windows et Linux utilisent encore `SharedPreferences`. Le journal reste
enregistré avec `SharedPreferences`; les conversations IA et les données de
cultures/offres de démonstration restent en mémoire. La synchronisation avec
un serveur n’est pas encore activée : elle nécessitera une API et une stratégie
de synchronisation.

## Notifications push

Le choix fait au démarrage est une préférence enregistrée localement; il ne
déclenche pas encore de notification push ni de demande d’autorisation système.
Pour activer les push, il faudra configurer un projet Firebase pour Android et
iOS, intégrer Firebase Cloud Messaging et les réglages APNs d’Apple, demander
l’autorisation sur le téléphone, puis ajouter un serveur qui conserve les
jetons d’appareil et envoie les alertes. La clé d’administration Firebase devra
rester sur le serveur, jamais dans l’application.

## Journal de culture et médias

Les tâches d'entretien du journal sont générées par Gemini pour chaque parcelle,
en tenant compte de la plante, de son âge, de sa localisation, de la saison et
de la météo disponible. Elles sont actualisées à chaque nouveau jour lorsque
l'application est ouverte; un bouton permet aussi de les régénérer. Les notes,
les tâches cochées et les photos compressées du journal sont conservées sur
l'appareil et restent associées à leur parcelle. Chaque note est enregistrée
dans une liste datée; les anciens journaux à note unique restent lisibles.

Le journal et l'assistant peuvent importer une image depuis la galerie ou la
caméra. Une image envoyée dans l'assistant est transmise à Gemini pour analyse.
Le bouton micro dicte en français dans le champ de message; l'envoi reste à la
main de l'utilisateur.

Les paramètres de profil, l’adresse/commune, la position GPS et les préférences
Mobile Money sont enregistrés localement. La position nécessite l’autorisation
de l’utilisateur; ses coordonnées ne sont pas affichées et l’adresse/commune
est renseignée dans le profil. Les offres IA sont pour l’instant des
propositions sans tarifs ni paiement activé; aucune authentification en ligne
ni connexion à un opérateur Mobile Money n’est encore configurée.

## Architecture

```
lib/
├── main.dart                 # Point d'entrée
├── theme/                    # Couleurs & ThemeData (Poppins, M3)
├── models/                   # ParcelModel, DeviceModel, CropModel…
├── services/                 # SQLite locale & MockAgriService (API-ready)
├── providers/                # AgriProvider (Provider)
├── widgets/                  # AppCard, MetricCard, SparklineChart…
└── screens/                  # Parcours initial et écrans navigables
    ├── onboarding_screen.dart
    ├── dashboard_screen.dart
    ├── crops_screen.dart
    ├── parcel_detail_screen.dart
    ├── advice_screen.dart
    ├── assistant_screen.dart
    ├── marketplace_screen.dart
    ├── profile_screen.dart
    └── main_shell.dart
```

## Écrans

1. **Accueil** — Dashboard météo Kinshasa, statut global, métriques sol, alertes IA
2. **Mes Cultures** — Parcelles, suggestions mensuelles par catégorie et proposition libre
3. **Détail Parcelle** — Mesures de la parcelle, diagnostic IA, journal et vente de récolte
4. **Conseils** — Recherche, fiches cultures et guides adaptés à la saison actuelle
5. **Assistant IA** — Chat bot violet/vert avec prompts rapides
6. **Marketplace** — Offres C2C locales Kinshasa et modification des offres vendeur
7. **Paramètres** — Profil, partage GPS, configuration Mobile Money,
   forfaits IA à venir, notifications et appairage de boîtier simulé
