# Lia

Lia met en lien des donateurs (Bénin, Togo, France et diaspora) avec des orphelinats et des associations **vérifiés** au Bénin : dons d'objets, dons d'argent, parrainages, collectes, bénévolat.

## Démarrer

Il suffit d'OrbStack sur le Mac (voir [docs/INSTALL_MAC.md](docs/INSTALL_MAC.md)).

```bash
./lia setup
```

```bash
./lia dev
```

`./lia help` liste toutes les commandes : `dev`, `app`, `admin`, `test`, `lint`, `db-reset`, `gen`, `build-android`, `shell`…

## Organisation du dépôt

| Dossier | Contenu |
|---|---|
| `apps/mobile` | L'application Flutter (iOS, Android, et web pour les essais) |
| `apps/admin` | Le back-office de l'équipe Lia (Flutter Web) |
| `packages/lia_core` | Code partagé : thème et jetons de design, polices, illustrations, traductions FR/EN, pays et devises, composants |
| `supabase` | Base de données (migrations SQL, sécurité par ligne, tests pgTAP), Edge Functions |
| `web` | Pages web publiques (légales, `/don`, partages) — phase 10 |
| `docker` | Images Docker : outils (Flutter, Supabase CLI, Node, Deno) et Android |
| `docs` | Cahier des charges, prototype, documents de suivi |

Chaque fonctionnalité de l'app suit `features/<nom>/data|domain|ui`.

## Documents

| Document | À quoi il sert |
|---|---|
| [docs/PROMPT_LIA_V1.md](docs/PROMPT_LIA_V1.md) | Le cahier des charges de la V1 |
| [docs/lia-prototype.html](docs/lia-prototype.html) | Le prototype, source de vérité pour l'interface et les textes |
| [docs/MARQUE.md](docs/MARQUE.md) | La marque dans l'app : couleurs, polices, logo, motif, voix, règles à ne pas casser |
| [docs/ECRANS.md](docs/ECRANS.md) | Tous les écrans, leur route et leur avancement |
| [docs/ACCES.md](docs/ACCES.md) | Les comptes et les clés à créer, et quand |
| [docs/INSTALL_MAC.md](docs/INSTALL_MAC.md) | Installation pas à pas |
| [docs/JOURNAL.md](docs/JOURNAL.md) | Ce qui est fait, phase par phase |

## Données de démonstration (en local)

`./lia db-reset` recharge la base avec les données du prototype : 5 associations, besoins, départs, événements, dons…
Comptes de démo sans mot de passe (connexion par code e-mail, lisible dans Mailpit : http://localhost:54324) :
`admin@lia.test` (équipe Lia), `colombes@lia.test` (responsable des Colombes), `ayaba@lia.test` (donatrice en France), `rodrigue@lia.test` et `sena@lia.test` (donateurs au Bénin).
Code d'invitation de démo des Petites Mains : `246810`. Studio de la base : http://localhost:54323.

## Pile technique (gratuite)

Flutter (Riverpod, go_router, flutter_map) · Supabase (PostgreSQL + RLS, Auth, Storage, Realtime, Edge Functions) · Cloudflare Pages · Firebase Cloud Messaging (push uniquement) · Resend · Sentry · GitHub Actions.

## Règles

- Aucun secret dans Git : `.env` est ignoré, et `.env.example` documente chaque variable. `.env` ne contient que la configuration **publique** de l'app ; les secrets serveur vont dans `supabase/functions/.env`.
- Polices Baloo 2 et DM Sans sous licence SIL OFL (fichiers de licence dans `packages/lia_core/assets/fonts`).
