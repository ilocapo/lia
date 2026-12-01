# Accès à créer

Ce que vous seule pouvez faire : créer les comptes et récupérer les clés.
Claude n'attend jamais un accès pour avancer : il utilise des bouchons (mocks) et branche le vrai service quand l'accès est prêt.

Légende : ✅ fait · ⏳ à faire maintenant · 💤 pas encore nécessaire

| | Accès | Coût | Nécessaire à partir de | Où ça va |
|---|---|---|---|---|
| ✅ | OrbStack (Docker) sur le Mac | gratuit (usage personnel) | Phase 1 | Application Mac |
| ✅ | Nom et e-mail pour les commits | gratuit | Phase 1 | `git config` du dépôt |
| ✅ | Dépôt GitHub privé `ilocapo/lia` | gratuit | Phase 1 | `git remote` (SSH) |
| ⏳ | Clé SSH `~/.ssh/lia_github` ajoutée sur GitHub (https://github.com/settings/ssh/new) | gratuit | Maintenant (pour `./lia push`) | Compte GitHub → SSH keys |
| ⏳ | Projet Supabase `lia-dev` (gratuit) : nécessaire pour tester l'app web depuis un téléphone sans le Mac | gratuit | Maintenant | `.env` : `SUPABASE_URL`, `SUPABASE_ANON_KEY` |
| 💤 | Identifiants « Se connecter avec Google » (Google Cloud) | gratuit | Phase 3 | Tableau de bord Supabase → Auth → Google |
| 💤 | Application Facebook (Meta for Developers) | gratuit | Phase 3 (peut attendre) | Tableau de bord Supabase → Auth → Facebook |
| 💤 | Compte Apple Developer | **99 $ par an** | Plus tard (apps natives ; lancement web-first, voir `docs/DECISIONS.md`). Se connecter avec Apple attend aussi. | Supabase → Auth → Apple ; Codemagic |
| 💤 | Codemagic (constructions iOS dans le cloud) | gratuit (500 min/mois) | Plus tard (quand le compte Apple existe) | Relié au dépôt GitHub |
| 💤 | Association loi 1901 déclarée, compte bancaire, compte HelloAsso | gratuit | Phase 5 (le mode manuel marche sans) | `supabase/functions/.env` |
| 💤 | Compte marchand FedaPay ou KKiaPay | frais par transaction | Phase 5 | `supabase/functions/.env` |
| 💤 | Numéro Mobile Money de Lia (paiement manuel) | — | Phase 5 | Back-office |
| ⏳ | Compte Cloudflare (Pages) : **prioritaire au lancement** | gratuit | Dès que possible, au plus tard phase 10 | Relié au dépôt GitHub |
| ⏳ | Nom de domaine : **prioritaire au lancement** | **environ 10 € par an** | Dès que possible, au plus tard phase 10 | Cloudflare |
| 💤 | Resend (ou Brevo) pour les e-mails | gratuit | Phase 11 | Supabase → Auth → SMTP |
| 💤 | Projet Firebase (notifications push uniquement) | gratuit | Phase 11 | `secrets/` (fichiers ignorés par Git) |
| 💤 | Sentry | gratuit | Phase 12 | `.env` : `SENTRY_DSN` |
| 💤 | Compte Google Play Console | **25 $ une seule fois** | Plus tard (apps natives) | — |
| 💤 | Projet Supabase `lia-prod` | gratuit | Phase 13 | `.env` de production |
| 💤 | Déclaration APDP (Bénin) | à vérifier | Avant la mise en ligne | — |

Chaque accès aura, le moment venu, sa fiche ici : le lien exact, les étapes clic par clic, où coller le résultat et comment vérifier que ça marche.
