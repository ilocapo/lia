# Prévisualisation web (Cloudflare Pages + Supabase lia-dev)

But : ouvrir l'app Lia dans Safari ou Chrome **sur votre téléphone**, sans le Mac.
Tout se fait depuis un navigateur. Aucun secret n'est écrit dans Git : les deux valeurs dont l'app a besoin sont publiques (voir étape 4) et se saisissent dans le tableau de bord Cloudflare.

> Les écrans de Supabase, Cloudflare et GitHub changent souvent. Les libellés ci-dessous sont ceux que je connais ; si un bouton a changé de nom, dites-moi ce que vous voyez.

## Voie la plus rapide : GitHub Pages (sans Cloudflare, sans carte)

Le dépôt est public, donc GitHub Pages est gratuit. L'adresse sera **https://ilocapo.github.io/lia/**.

1. Sur github.com, dépôt `ilocapo/lia` → **Settings → Pages → Build and deployment → Source : GitHub Actions**. C'est le seul réglage à faire.
2. **Actions → Pages → Run workflow** (ou simplement une poussée sur `main` ou sur la branche de travail).
3. Au bout de 8 à 10 minutes, l'adresse ci-dessus répond. Sans Supabase, seuls les écrans d'entrée marchent (voir « Ce qui ne marchera pas »).
4. Pour brancher les données : après l'étape 4 de la liste plus bas, **Settings → Secrets and variables → Actions → onglet Variables** : créer `SUPABASE_URL` et `SUPABASE_ANON_KEY` (la clé *publishable*, jamais la clé secrète), puis relancer le workflow. À l'étape 6, utiliser `https://ilocapo.github.io/lia/` comme adresse du site dans Supabase.

Si GitHub refuse le déploiement depuis la branche de travail (« environment protection rules »), il faut soit fusionner la branche dans `main`, soit autoriser la branche dans **Settings → Environments → github-pages**.
Limites propres à GitHub Pages : une adresse comme `/lia/a/colombes` répond avec le code 404 mais affiche bien l'app (invisible pour les personnes, mais mauvais pour le référencement) ; pas de réglage de cache. Cloudflare Pages reste le meilleur choix pour la mise en production.

## Ce que fait le dépôt (déjà prêt)

| Fichier | Rôle |
|---|---|
| `tools/cloudflare-build.sh` | Installe Flutter 3.47.5, lit les variables, construit l'app web dans `apps/mobile/build/web`. |
| `apps/mobile/web/_redirects` | Routage : toute adresse renvoie vers l'app (`/* /index.html 200`). |
| `apps/mobile/web/_headers`, `lia-sw.js`, `manifest.json` | En-têtes de cache, hors connexion de base, manifeste PWA (étape C). |
| `supabase/preview/1-schema.sql` | Toutes les migrations dans l'ordre (à coller dans Supabase). |
| `supabase/preview/2-demo-data.sql` | Données de démonstration (à coller après). |
| `tools/make-preview-sql.sh` | Régénère les deux fichiers SQL après chaque nouvelle migration. |

## Ce que VOUS faites (dans cet ordre)

### 1. Créer le projet Supabase `lia-dev`
1. Allez sur https://supabase.com, **Sign in with GitHub**.
2. **New project** : nom `lia-dev`, plan **Free**, région en Europe (Paris ou Francfort).
3. Choisissez un mot de passe de base de données et gardez-le dans votre gestionnaire de mots de passe. L'app n'en a pas besoin.
4. Attendez deux minutes que le projet soit prêt.

### 2. Créer les tables et les données
1. Dans Supabase : **SQL Editor** → **New query**.
2. Sur GitHub, ouvrez `supabase/preview/1-schema.sql` (branche `claude/focused-ritchie-jpf3oy`), touchez le bouton **Copy raw file**, collez dans l'éditeur, **Run**. Résultat attendu : « Success ».
3. Recommencez avec `supabase/preview/2-demo-data.sql` (après le premier, jamais avant).
4. Si une erreur s'affiche, envoyez-moi son texte exact : n'essayez pas de la contourner.

### 3. Régler la connexion par e-mail
1. **Authentication → Emails → Templates**. Pour **Confirm signup** et **Magic link** :
   - Subject : `Votre code Lia · Your Lia code`
   - Message : le contenu de `supabase/templates/sign_in_code.html`.
   Sans cela, l'e-mail contient un lien et non le code à 6 chiffres que l'app demande : la connexion échouerait.
2. **Authentication → Sign In / Providers → Email** : activé, longueur du code **6**, « Confirm email » **désactivé**.
3. Les adresses (URL Configuration) se règlent à l'étape 6, quand vous connaîtrez l'adresse de l'app.

### 4. Relever les deux valeurs publiques
**Project Settings → API** (ou « API Keys ») :
- `Project URL` → sera `SUPABASE_URL` (forme `https://xxxx.supabase.co`).
- la clé **publishable** (`sb_publishable_…`) ou, à défaut, la clé **anon** → sera `SUPABASE_ANON_KEY`.

**Ne copiez jamais** la clé `secret` ni `service_role` : elle donne tous les droits et ne doit apparaître nulle part dans l'app ni dans Git.

### 5. Créer le site sur Cloudflare Pages
1. https://dash.cloudflare.com : créer un compte (gratuit, sans carte bancaire).
2. **Workers & Pages → Create → Pages → Connect to Git** (« Import an existing Git repository »).
3. Autorisez GitHub **pour le seul dépôt `ilocapo/lia`**.
4. Projet : nom `lia` (l'adresse sera `https://lia.pages.dev`, ou `lia-xxx.pages.dev` si le nom est pris).
5. **Production branch** : `claude/focused-ritchie-jpf3oy` pour l'instant (à remplacer par `main` plus tard).
6. Réglages de build :
   - Framework preset : **None**
   - Build command : `bash tools/cloudflare-build.sh`
   - Build output directory : `apps/mobile/build/web`
   - Root directory : laisser vide
7. **Environment variables** (production) :
   - `SUPABASE_URL` = la valeur de l'étape 4
   - `SUPABASE_ANON_KEY` = la clé publishable de l'étape 4
   - `LIA_ENV` = `dev`
8. **Save and Deploy**. Le premier build dure environ 10 minutes (installation de Flutter comprise).

### 6. Dire à Supabase quelle est l'adresse de l'app
Quand Cloudflare affiche l'adresse (par exemple `https://lia.pages.dev`) :
- Supabase → **Authentication → URL Configuration** : **Site URL** = cette adresse ; **Redirect URLs** : ajouter `https://lia.pages.dev/**`.
- Cloudflare → Settings → Environment variables : ajouter `PUBLIC_WEB_URL` = la même adresse, puis relancer le déploiement.

### 7. Ouvrir sur le téléphone
Ouvrez l'adresse dans Safari (iPhone) ou Chrome (Android). Pour l'installer : iPhone, **Partager → Sur l'écran d'accueil** ; Android, menu ⋮ → **Installer l'application**.
Connectez-vous avec **votre propre adresse e-mail** (voir limites ci-dessous).

### 8. (Facultatif) Vous donner le rôle admin
Après votre première connexion, dans le SQL Editor :
```sql
update public.profiles set role = 'admin'
where id = (select id from auth.users where email = 'VOTRE@ADRESSE');
```

## État de lia-dev (décembre 2026)
- Projet Supabase `lia-dev` créé ; ses deux valeurs publiques sont enregistrées comme variables Actions du dépôt (`SUPABASE_URL`, `SUPABASE_ANON_KEY`).
- Supabase impose un SMTP personnalisé pour modifier les modèles d'e-mail : Resend branché (`smtp.resend.com`, port 465). Sans domaine, Resend n'envoie qu'à l'adresse du compte Resend.

## Ce qui ne marchera pas, et pourquoi

**Tant que `lia-dev` n'existe pas** (ou que les deux variables manquent) :
- L'app s'ouvre et les écrans qui n'ont besoin d'aucune donnée marchent : bienvenue, langue et pays, écran de valeur, guide.
- Ne marche pas : le code de connexion par e-mail, l'accueil avec les vrais besoins, la demande « Association » (elle s'enregistre en base). Ces écrans affichent un message d'erreur.

**Même avec `lia-dev`** :
- **E-mails** : à ma connaissance, le service d'e-mail intégré de Supabase n'envoie qu'aux adresses des membres de votre organisation Supabase, et très peu par heure. Vous recevrez donc votre code, mais pas un testeur extérieur. Pour les autres, il faudra un service d'e-mail (Resend) et un nom de domaine (phase 11). **À vérifier dans le tableau de bord.**
- Les comptes de démo `…@lia.test` ne reçoivent aucun e-mail : utilisez votre adresse (étape 8 pour l'admin).
- Google, Apple et Facebook : boutons cachés, tant que les comptes n'existent pas.
- Le manifeste PWA est encore celui par défaut (nom « lia », pas d'icône aux couleurs de Lia, pas de hors connexion) : c'est l'étape C.
- Lecture à voix haute du guide : non testée sur iPhone (dépend des voix du téléphone).
- Premier chargement lourd : voir le rapport de l'étape B (environ 5 à 6 Mo transférés).
- Un projet Supabase gratuit se met en pause après environ une semaine sans activité.

## Ce que j'ai vérifié et ce que je n'ai pas vérifié
- Vérifié : le script construit l'app web avec Flutter **3.50.1** (pas la 3.47.5 de la production) et copie bien `_redirects` dans le dossier de sortie. Le tag Flutter 3.47.5 existe sur GitHub.
- Non vérifié : le build avec Flutter 3.47.5, le build sur Cloudflare, le SQL dans l'éditeur Supabase hébergé (je l'ai seulement assemblé), le fonctionnement sur un vrai téléphone.
