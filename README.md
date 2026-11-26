# Pet’Match

Pet’Match est une application Flutter de démonstration autour de l’adoption
responsable. Elle permet de créer un compte, de parcourir des profils
d’animaux, d’enregistrer ses favoris par compte et de rechercher des
organisations dans un annuaire public.

> Les animaux et les refuges affichés dans le catalogue sont fictifs.
> L’annuaire public ne garantit pas que chaque organisation soit un refuge.
> L’application ne réalise pas d’adoption et n’envoie pas de message.

## Fonctionnalités

- Inscription et connexion avec un questionnaire d’adoption.
- Consultation et filtrage des profils selon les espèces choisies ou par
  espèce.
- Favoris enregistrés par compte dans PostgreSQL.
- Recherche d’organisations via l’API publique Recherche d’entreprises.
- API Dart Shelf et base de données PostgreSQL pour les comptes et les profils.
- Illustrations dessinées dans l’application quand une photo adaptée manque.

## Prérequis

- Flutter et Dart compatibles avec les versions indiquées dans `pubspec.yaml`.
- Android Studio avec les extensions Flutter et Dart, si tu utilises Android.
- Docker Desktop pour démarrer l’API et PostgreSQL.

## Démarrer le projet

Depuis la racine du dépôt, lance d’abord le backend :

```bash
docker compose --file backend/docker-compose.yml up --build
```

Si le port local `8080` est déjà utilisé, démarre le backend sur `8081` :

```bash
PETMATCH_API_HOST_PORT=8081 docker compose --file backend/docker-compose.yml up --build
```

Si tu avais déjà démarré la base avant ces changements, applique les deux
migrations ci-dessous après le démarrage. Elles ajoutent les favoris et
corrigent les images des profils de démonstration sans supprimer les comptes :

```bash
docker compose --file backend/docker-compose.yml exec -T database \
  psql -U petmatch -d petmatch < backend/database/003_user_favorites.sql
docker compose --file backend/docker-compose.yml exec -T database \
  psql -U petmatch -d petmatch < backend/database/004_fix_demo_animal_photos.sql
```

Dans un second terminal, récupère les dépendances et démarre l’application :

```bash
flutter pub get
flutter run
```

Dans Android Studio, ouvre le dossier du projet, démarre un émulateur Android,
choisis `lib/main.dart`, puis lance l’application. Le backend Docker doit rester
démarré dans un terminal séparé.

L’émulateur Android utilise automatiquement `10.0.2.2:8080` pour joindre
l’API locale. Sur un téléphone Android connecté au même réseau Wi-Fi que
l’ordinateur, remplace l’adresse par l’adresse IP locale de l’ordinateur :

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080
```

Remplace `192.168.1.10` par la bonne adresse. Si tu as utilisé le port `8081`,
indique-le aussi dans l’URL, par exemple `http://10.0.2.2:8081` pour un
émulateur. Dans Android Studio, ajoute alors
`--dart-define=API_BASE_URL=http://10.0.2.2:8081` aux arguments de lancement
Flutter. Cette adresse HTTP est prévue pour le développement local ; un
déploiement public doit utiliser HTTPS.

## Vérifier le projet

```bash
flutter analyze
flutter test
```

Pour vérifier le backend :

```bash
cd backend
dart pub get
dart analyze
dart test
```

L’API répond sur `http://localhost:8080`. Sa route de santé est
`GET /api/health`. PostgreSQL utilise le port `5432`.
Les favoris utilisent `GET` et `POST /api/me/favorites`, ainsi que
`DELETE /api/me/favorites/<animalId>`.

Pour arrêter le backend :

```bash
docker compose --file backend/docker-compose.yml down
```

Pour supprimer également la base de démonstration, ajoute `--volumes` à cette
commande.

## Organisation du code

- `lib/main.dart` et `lib/app/` : démarrage, thème et restauration de session.
- `lib/pages/` : écrans de connexion, d’accueil et d’annuaire.
- `lib/donnees/` : modèles et communication avec l’API.
- `lib/fonctionnalites/` : composants réutilisés dans l’interface.
- `assets/animals/` : images locales des profils de démonstration.
- `backend/lib/src/` : routes et logique de l’API.
- `backend/database/` : schéma PostgreSQL et données de démonstration.
- `test/` et `backend/test/` : tests de l’application et du backend.
- `docs/fiche-oral.md` : explications pour présenter le projet.

Avant un déploiement public, il faudra notamment configurer HTTPS, remplacer
les identifiants de développement, restreindre les origines autorisées et
préparer la signature de l’application Android.
