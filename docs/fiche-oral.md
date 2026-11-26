# Fiche de préparation à l’oral — Pet’Match

## Présenter le projet en 30 secondes

> Pet’Match est une application Flutter qui aide à découvrir des animaux et à
> préparer une adoption. Il faut créer un compte ou se connecter pour accéder à
> l’application. Le questionnaire de profil est enregistré par un backend Dart
> avec une base PostgreSQL. L’annuaire des organisations vient d’une API
> publique d’entreprises : ce n’est pas une base d’annonces d’animaux, donc
> les résultats et les animaux de la démo ne sont pas tous vérifiés.

## Comment l’application est organisée

- [`lib/main.dart`](../lib/main.dart) : point de départ. Il lance `PetMatchApp`
  et ne contient pas la logique métier.
- [`lib/app/pet_match_app.dart`](../lib/app/pet_match_app.dart) : configure
  l’application et décide si l’on affiche l’écran d’inscription/connexion ou
  l’accueil après restauration de la session.
- [`lib/app/pet_match_theme.dart`](../lib/app/pet_match_theme.dart) : couleurs
  partagées de l’interface.
- [`lib/pages/`](../lib/pages) : les écrans complets (connexion, accueil,
  annuaire).
- [`lib/donnees/`](../lib/donnees) : les modèles de données et le client qui
  échange avec le backend.
- [`lib/fonctionnalites/`](../lib/fonctionnalites) : les composants d’interface
  utilisés dans les écrans, par exemple les cartes d’animaux, les favoris et
  les menus.
- [`backend/lib/src/`](../backend/lib/src) : les routes HTTP, la validation,
  l’accès aux données et la recherche d’organisations.
- [`backend/database/`](../backend/database) : le schéma SQL et les données de
  démonstration.
- [`assets/animals/`](../assets/animals) : les images locales de la démo.

**À retenir :** `pages` = écrans ; `donnees` = informations et échanges avec le
serveur ; `fonctionnalites` = éléments d’interface réutilisés ; `app` = mise en
route et apparence générale.

## Le parcours d’une personne qui utilise l’application

1. Au lancement, [`PetMatchApp`](../lib/app/pet_match_app.dart) essaie de
   restaurer la session enregistrée sur l’appareil.
2. S’il n’y a pas de session valide, l’application affiche
   [`AuthenticationPage`](../lib/pages/authentication_page.dart). On peut
   créer un compte avec le questionnaire ou se connecter.
3. Le formulaire appelle le client
   [`PetMatchApi`](../lib/donnees/pet_match_api.dart), qui envoie une requête
   HTTP au backend et reçoit du JSON.
4. Le backend vérifie les informations, les enregistre dans PostgreSQL et
   renvoie un jeton de session. L’application conserve ce jeton dans le stockage
   sécurisé de l’appareil.
5. Une fois la session établie, [`PetMatchHome`](../lib/pages/pet_match_home.dart)
   charge les profils d’animaux. Les onglets permettent de les découvrir, de
   voir le catalogue, les favoris et l’annuaire.
6. À la prochaine ouverture, le jeton sert à demander au backend le compte et
   le questionnaire. À la déconnexion, le jeton local est supprimé et la
   session serveur est révoquée.

## Le trajet des données

```text
Écran Flutter
    ↓ requête HTTP / réponse JSON
Client de données : lib/donnees/pet_match_api.dart
    ↓
API Dart Shelf : backend/lib/src/app.dart
    ↓ requêtes SQL
PostgreSQL : backend/database/
```

Le Flutter ne se connecte pas directement à PostgreSQL. Le backend fait le
contrôle des données et fournit une API entre l’application et la base.

### Inscription et connexion

- Routes principales : `POST /api/auth/register`, `POST /api/auth/login`,
  `GET /api/me` et `POST /api/auth/logout`.
- Le questionnaire demande le type de logement, un extérieur, la présence
  d’enfants, les autres animaux, le temps d’absence, les espèces recherchées et
  l’expérience.
- La base génère un identifiant UUID pour le compte.
- Le mot de passe n’est pas conservé en clair : le backend enregistre son
  empreinte bcrypt.
- Le jeton de session est aléatoire. L’application le conserve de façon
  sécurisée ; le serveur n’en garde que l’empreinte SHA-256.
- Les données du compte, du questionnaire et des sessions sont définies dans
  [`001_schema.sql`](../backend/database/001_schema.sql) et manipulées dans
  [`auth.dart`](../backend/lib/src/auth.dart).

### Animaux

- Les profils de démonstration viennent de
  [`002_seed.sql`](../backend/database/002_seed.sql) : ils sont fictifs.
- Le filtre « Ma sélection » utilise les espèces choisies dans le questionnaire.
  Les filtres permettent aussi d’afficher séparément chiens, chats, lapins,
  rongeurs et autres animaux.
- `GET /api/animals` est géré par
  [`app.dart`](../backend/lib/src/app.dart), puis
  [`animals.dart`](../backend/lib/src/animals.dart) lit les animaux et leur
  refuge dans PostgreSQL.
- [`pet_profile.dart`](../lib/donnees/pet_profile.dart) transforme les données
  reçues en objets que Flutter peut afficher.
- Les images sont des fichiers locaux dans `assets/animals/`.
- Les portraits manquants pour certains profils fictifs sont dessinés par
  Flutter afin d’éviter d’afficher une photo d’une autre espèce.
- La migration
  [`004_fix_demo_animal_photos.sql`](../backend/database/004_fix_demo_animal_photos.sql)
  met aussi à jour les chemins d’image des animaux déjà présents dans une base
  existante.
- Les favoris sont associés au compte dans la table `user_favorites`. Les
  routes `GET` et `POST /api/me/favorites` et
  `DELETE /api/me/favorites/<animalId>` les chargent, ajoutent et retirent.
  La table est créée par
  [`003_user_favorites.sql`](../backend/database/003_user_favorites.sql).

### Annuaire des organisations

- L’écran se trouve dans
  [`animal_organization_directory.dart`](../lib/pages/animal_organization_directory.dart).
- Le backend interroge l’API publique Recherche d’entreprises de data.gouv.fr,
  filtre certaines réponses et les enregistre en base en les dédoublonnant par
  SIREN : voir
  [`organization_directory.dart`](../backend/lib/src/organization_directory.dart).
- Cette API recense des entreprises et associations, pas des refuges ni des
  annonces d’adoption vérifiées. Une organisation affichée n’est donc pas
  nécessairement un refuge.
- La démo ne synchronise pas d’annonces et n’envoie pas réellement de messages
  aux refuges.

## Si on me demande « où aller chercher ? »

| Sujet de la question | Fichier ou dossier |
|---|---|
| Démarrage de l’application | [`lib/main.dart`](../lib/main.dart) |
| Écran affiché après le démarrage et gestion de session | [`lib/app/pet_match_app.dart`](../lib/app/pet_match_app.dart) |
| Couleurs de l’interface | [`lib/app/pet_match_theme.dart`](../lib/app/pet_match_theme.dart) |
| Inscription, connexion et formulaire | [`lib/pages/authentication_page.dart`](../lib/pages/authentication_page.dart) |
| Navigation, catalogue et favoris | [`lib/pages/pet_match_home.dart`](../lib/pages/pet_match_home.dart) |
| Dessin des portraits de remplacement | [`lib/fonctionnalites/accueil/pet_portrait.dart`](../lib/fonctionnalites/accueil/pet_portrait.dart) |
| Composants d’interface de l’accueil | [`lib/fonctionnalites/accueil/`](../lib/fonctionnalites/accueil) |
| Requêtes Flutter et jeton de session | [`lib/donnees/pet_match_api.dart`](../lib/donnees/pet_match_api.dart) |
| Format d’un animal ou refuge côté Flutter | [`lib/donnees/pet_profile.dart`](../lib/donnees/pet_profile.dart) |
| Routes disponibles | [`backend/lib/src/app.dart`](../backend/lib/src/app.dart) |
| Mots de passe, comptes et questionnaire | [`backend/lib/src/auth.dart`](../backend/lib/src/auth.dart) |
| Recherche ou format des profils animaux côté serveur | [`backend/lib/src/animals.dart`](../backend/lib/src/animals.dart) |
| Appel à l’annuaire public | [`backend/lib/src/organization_directory.dart`](../backend/lib/src/organization_directory.dart) |
| Tables et relations SQL | [`backend/database/001_schema.sql`](../backend/database/001_schema.sql) |
| Migration des favoris | [`backend/database/003_user_favorites.sql`](../backend/database/003_user_favorites.sql) |
| Correction des images de démonstration | [`backend/database/004_fix_demo_animal_photos.sql`](../backend/database/004_fix_demo_animal_photos.sql) |
| Comptes et animaux de démonstration | [`backend/database/002_seed.sql`](../backend/database/002_seed.sql) |
| Lancement de l’API et de PostgreSQL | [`backend/docker-compose.yml`](../backend/docker-compose.yml) |

## Questions probables et réponses simples

**Pourquoi un backend ?**

Pour séparer l’application mobile de la base, vérifier les données côté
serveur, gérer les comptes et centraliser les appels vers l’annuaire public.

**Pourquoi PostgreSQL ?**

Les données sont liées : un animal dépend d’un refuge, et un questionnaire
dépend d’un compte. Une base relationnelle permet de représenter et contrôler
ces relations.

**Pourquoi l’annuaire n’affiche-t-il pas seulement des refuges ?**

J’ai utilisé l’annuaire public des entreprises comme solution de remplacement,
car il n’y avait pas d’API de refuges intégrée au projet. Il aide à trouver des
organisations, mais ne fournit pas des annonces d’adoption vérifiées. C’est une
limite connue, pas une preuve que chaque résultat est un refuge.

**Les animaux peuvent-ils être adoptés depuis l’application ?**

Non. Ce sont des profils fictifs de démonstration. L’application montre une
interface et des informations d’exemple, mais ne confirme aucune disponibilité
et ne finalise pas d’adoption.

**Où sont enregistrés les favoris ?**

Dans la table `user_favorites`, reliée au compte et à l’animal. Les favoris
restent donc disponibles après fermeture et reconnexion au même compte.

**Comment l’application sait-elle qui est connecté ?**

Elle conserve un jeton sécurisé, puis le présente au backend. Le backend vérifie
ce jeton et renvoie le compte ; une session invalide ne donne pas accès à
l’accueil.

**Quelles sont les prochaines améliorations possibles ?**

Utiliser une source fiable d’annonces ou des refuges partenaires, proposer une
mise en relation réelle, puis renforcer le déploiement (HTTPS, secrets adaptés,
vérification d’adresse e-mail et limitation des tentatives de connexion).

## Démonstration à l’oral

1. Montrer l’écran de connexion/inscription et expliquer le questionnaire.
2. Expliquer qu’une session est créée et que l’accès à l’accueil est protégé.
3. Parcourir les profils, les filtres et les favoris.
4. Montrer l’annuaire, en précisant sa source publique et sa limite.
5. Terminer en distinguant clairement ce qui est fonctionnel (compte, API,
   base et navigation) de ce qui est simulé (annonces, refuges de démonstration
   et envoi de messages).

## Lancer le projet

Depuis la racine, démarrer le backend :

```bash
docker compose --file backend/docker-compose.yml up --build
```

Si la base existait déjà, les scripts d’initialisation Docker ne sont pas
rejoués automatiquement. Appliquer les migrations décrites dans le README
ajoute la table des favoris et corrige les images sans supprimer les comptes.

Dans un autre terminal :

```bash
flutter run
```

Les tests Flutter se lancent avec `flutter test` et l’analyse du code avec
`flutter analyze`. Ils vérifient notamment les modèles, les routes Flutter des
favoris, les filtres par espèce et les illustrations de remplacement.
`dart test` vérifie le questionnaire, le hachage du mot de passe et les
requêtes préliminaires CORS pour la suppression d’un favori.

## Utiliser Android Studio

1. Ouvrir le dossier racine du projet dans Android Studio. Il faut que les
   extensions Flutter et Dart soient installées.
2. Démarrer Docker et lancer le backend avec la commande ci-dessus. Laisser ce
   terminal ouvert.
3. Créer ou démarrer un émulateur Android dans le gestionnaire d’appareils.
4. Sélectionner `lib/main.dart` comme point de démarrage, choisir l’émulateur,
   puis cliquer sur **Run**.

L’émulateur utilise `10.0.2.2` pour accéder au serveur qui tourne sur
l’ordinateur. `localhost` désigne l’émulateur lui-même, pas l’ordinateur.
Sur un vrai téléphone, il faut utiliser l’adresse IP locale de l’ordinateur
et connecter les deux appareils au même réseau.

Le manifeste Android principal déclare l’accès à Internet. Le trafic HTTP non
chiffré est autorisé uniquement en mode debug pour le backend local. Une
version destinée à être publiée doit utiliser un serveur HTTPS et une
signature Android de publication.

## Quelques mots techniques à connaître

- **Widget** : un élément d’interface Flutter. Un bouton, un texte ou une page
  sont des widgets.
- **État** : les informations qui peuvent changer pendant l’utilisation,
  comme l’onglet sélectionné ou la liste des favoris. `StatefulWidget` sert
  notamment aux écrans qui doivent se redessiner quand ces informations
  changent.
- **API** : un ensemble de routes qui permet à l’application de demander ou
  d’envoyer des données au serveur.
- **JSON** : le format utilisé pour échanger ces données entre Flutter et
  l’API.
- **Base relationnelle** : PostgreSQL stocke les comptes, questionnaires,
  animaux et refuges dans des tables reliées entre elles.
- **Jeton de session** : une valeur temporaire qui prouve au serveur qu’un
  compte est connecté. L’application le conserve dans le stockage sécurisé
  de l’appareil ; la base conserve son empreinte, pas le jeton en clair.

Pour expliquer l’organisation, je peux dire que Flutter affiche les écrans,
`PetMatchApi` envoie les requêtes HTTP, le backend vérifie et traite les
informations, puis PostgreSQL les conserve. L’application mobile ne se
connecte jamais directement à la base de données.

## Ce que vérifient les tests

- `flutter analyze` recherche des problèmes de code et de style dans Flutter.
- `flutter test` vérifie la conversion des données JSON en modèles et le
  chargement des informations de compte.
- `dart analyze` vérifie le code du backend.
- `dart test` vérifie notamment la validation du questionnaire et le hachage
  des mots de passe.

Ces tests vérifient des parties précises du projet. Ils ne remplacent pas un
test complet sur un téléphone, ni un test de bout en bout avec l’API et la base
de données démarrées.

## Exemple de présentation en deux minutes

> Mon projet s’appelle Pet’Match. C’est une application mobile réalisée avec
> Flutter et Dart autour de l’adoption responsable. L’écran de connexion
> permet de créer un compte et de remplir un questionnaire sur le logement et
> les habitudes du foyer.
>
> L’application est séparée en plusieurs parties pour que le code soit plus
> facile à comprendre : les pages affichent les écrans, les composants
> réutilisables construisent l’interface et la partie données communique avec
> le serveur. Le serveur est une API écrite en Dart. Il vérifie les demandes et
> échange avec PostgreSQL ; l’application Flutter ne parle pas directement à
> la base.
>
> Après la connexion, la sélection d’espèces du questionnaire filtre les
> profils proposés. On peut parcourir les profils, les filtrer et garder des
> favoris. Les comptes et les questionnaires sont enregistrés dans la base.
> Les favoris sont également enregistrés par compte. Le catalogue contient
> des profils fictifs. L’annuaire utilise une API publique
> d’entreprises : ses résultats ne sont donc pas garantis comme étant des
> refuges ni des annonces vérifiées.
>
> J’ai ajouté des tests pour vérifier certains modèles, la validation du
> questionnaire et le hachage des mots de passe. Pour aller plus loin, je
> pourrais enregistrer les favoris par compte, trouver une source fiable
> d’annonces et préparer un déploiement HTTPS.
