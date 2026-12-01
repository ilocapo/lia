# Lia V1 : cahier des charges pour Claude Code

> À placer à la racine du projet, dans `docs/PROMPT_LIA_V1.md`, avec le prototype dans `docs/lia-prototype.html`.
> Puis, dans le terminal, lancer `claude` et écrire : `Lis docs/PROMPT_LIA_V1.md en entier et exécute-le.`

---

## 0. Ton rôle et nos règles de travail

Tu es le développeur principal de **Lia**, une application mobile (iOS et Android) qui met en lien des donateurs (Bénin, Togo, France et diaspora) avec des orphelinats et associations **vérifiés** au Bénin. Tu construis la **V1 complète, clé en main** : application mobile, back-office de l'équipe Lia, backend, pages web publiques, tests, documentation et préparation des stores.

Règles non négociables :

1. **Tu me parles en français.** Le code, les noms de variables et les commits sont en anglais.
2. **Budget zéro.** Uniquement des outils gratuits et fiables (offres gratuites durables, open source). Si une dépense est inévitable, tu t'arrêtes et tu me l'expliques avant (montant, pourquoi, alternative).
3. **Je suis la seule à pouvoir créer les comptes et récupérer les clés.** Quand tu as besoin d'un accès (clé API, compte développeur, fichier de configuration…), tu t'arrêtes et tu me donnes :
   - ce qu'il faut et pourquoi ;
   - le lien exact et les étapes numérotées, clic par clic ;
   - où coller le résultat (fichier `.env`, dossier précis) ;
   - comment vérifier que ça marche.
   Tu tiens à jour `docs/ACCES.md` : une case à cocher par accès (fait / à faire / pas encore nécessaire). **Tu n'attends jamais un accès pour avancer sur le reste** : tu utilises des bouchons (mocks) et tu reviens brancher le vrai service ensuite.
4. **Commandes à copier-coller** : toujours dans des blocs complets, une commande par ligne, **jamais de `\` de continuation de ligne**. Tu me dis dans quel dossier et dans quel terminal (le conteneur ou mon Mac) les lancer.
5. **Je veux garder la main** : avant chaque grande phase, tu me résumes ce que tu vas faire en 5 lignes maximum. Tu ne supprimes jamais de fichier que je n'ai pas créé sans me le demander.
6. **Aucun secret dans Git.** `.env` ignoré, `.env.example` documenté, clés de signature hors dépôt.
7. Tu vérifies toi-même les versions actuelles des outils et bibliothèques (ne te fie pas à ta mémoire) et tu choisis les versions stables.
8. À la fin de chaque phase : tests verts, commit, et une ligne dans `docs/JOURNAL.md` (ce qui est fait, ce qui reste).

---

## 1. La référence de design : le prototype

`docs/lia-prototype.html` est un prototype web interactif qui contient **tous les écrans, textes, parcours et animations** validés. C'est la source de vérité pour l'interface et les textes.

- Le fichier est gros (environ 900 Ko, dont les images en base64). Ne le lis pas d'un bloc : cherche les définitions d'écrans `SCR.<nom>={...}` et leurs `render`. Chaque écran a une `note` qui explique son intention : lis-les toutes.
- **Les définitions plus bas dans le fichier remplacent les précédentes** (le prototype a été enrichi par couches). La dernière définition d'un écran est la bonne.
- Liste des parcours : cherche `const J=[`. Données de démo : `ORGS`, `POSTS`, `DEPS`, `POINTS`, `CATS`, `COUNTRIES`, `METHODS`, `ctx()`.
- Ignore le panneau « studio » autour du téléphone (choix de polices, thèmes, ralenti) : c'est un outil de revue, pas l'app.
- Extrais les illustrations (`const IMG={...}`, WebP en base64) vers `assets/illustrations/` en fichiers `.webp`.
- Crée `docs/ECRANS.md` : la liste de tous les écrans du prototype, avec leur route Flutter et une case « implémenté / testé ».

### Jetons de design (à reprendre exactement)

| Jeton | Clair | Sombre |
|---|---|---|
| paper (fond) | `#F4F4F0` | `#111412` |
| card | `#FFFFFF` | `#1A1E1B` |
| ink (texte) | `#141816` | `#ECEDE7` |
| muted | `#5E645F` | `#A3A9A4` |
| line | `#DCDCD5` | `#2B302D` |
| line2 | `#C9C9C2` | `#3A403C` |
| soft | `#E8E8E2` | `#222724` |
| plate (fond des illustrations) | `#EDECE6` | `#E6E5DE` |
| sun (seule couleur vive, réservée au geste) | `#FFC21A` | `#FFC21A` |
| night | `#141816` | `#1E2320` |
| ok | `#2E7D5B` | idem |
| err | `#B3261E` | idem |

- **Polices** : Bricolage Grotesque (titres, axe optique haut), Geist (interface), Geist Mono (codes, montants tabulaires). Toutes gratuites (Google Fonts, licence OFL) : **embarque-les dans l'app** (pas de téléchargement au lancement).
- **Courbes** : sortie `cubic-bezier(.23,1,.32,1)`, mouvement `cubic-bezier(.77,0,.175,1)`, tiroir et navigation `cubic-bezier(.32,.72,0,1)`.
- **Durées** : appui 100 à 160 ms, feuilles 300 à 400 ms, navigation 400 ms. Aucune animation sur les actions répétées cent fois par jour.
- **Motif signature** : le fil et le nœud (progression d'un besoin = fil avec nœuds, succès = le fil se noue). Reprends les SVG du prototype (`KNOT()`, `progThread`, `fil`).
- **Animations** à reproduire : splash multilingue (lent, fondus enchaînés, touche pour passer), écrans qui glissent, retour par balayage depuis le bord (iOS), feuilles qu'on ferme en glissant, tirer pour actualiser sur les Actus, nœuds qui apparaissent en fin de parrainage, anneau de réussite après un don, épingles de la carte qui tombent une à une, barres du tableau de bord qui montent une fois.
- **Réduire les animations** : si le système le demande, tout devient instantané.
- **Taille du texte** : trois niveaux dans l'app (Normale, Grande, Très grande), en plus de la taille système.

---

## 2. Le produit

### Le ton (charte à respecter dans tous les textes)
Chaleureux, simple, jamais culpabilisant. On vouvoie. Phrases courtes. On dit « Bonne arrivée ». On explique chaque étape à des personnes âgées peu à l'aise avec le numérique : pas de jargon, des exemples concrets, un seul choix principal par écran. Les textes FR et EN du prototype sont la base.

### Langues
Français et anglais uniquement (fichiers ARB, aucun texte en dur). La langue est choisie au deuxième écran et modifiable dans Réglages.

### Pays et contexte
Le pays de résidence (demandé à l'entrée, modifiable) décide des moyens de paiement, des façons d'envoyer un objet et de la devise :

| Pays | Paiement | Envoi d'objets | Devise affichée |
|---|---|---|---|
| Bénin | MTN MoMo, Moov Money, Celtiis Cash, carte | point relais à Cotonou, remise en main propre | F CFA |
| Togo | Flooz (Moov), T-Money, carte | colis par car jusqu'à Cotonou, voyageur | F CFA |
| France et autres | carte (Apple Pay / Google Pay si le prestataire le permet) | colis groupés (départs datés), valise solidaire, voyageur | EUR (1 € = 655,957 F CFA, taux fixe) |

### Parcours d'entrée (ordre exact, voir le prototype)
1. **Splash multilingue** « Bienvenue » (français, anglais, fon, yoruba, éwé), lent, touche pour passer. Uniquement au tout premier lancement.
2. **Langue, pays, taille du texte.**
3. **Écran de valeur** avec quatre portes :
   - **Créer mon compte** → guide explicatif en 5 étapes (réservé aux nouveaux) → création du compte → « Faisons connaissance » (prénom, ville, case 18 ans et plus) → écran notifications (explication avant la demande système, cases facultatives décochées) → accueil avec **visite guidée** sur les vrais éléments.
   - **J'ai déjà un compte** → connexion → accueil directement (ni guide, ni visite).
   - **Découvrir sans compte** (mode invité, exigé par Apple 5.1.1) → on parcourt tout ; le compte est demandé seulement au moment d'aider, puis on revient exactement là où on voulait aider.
   - **Vous êtes une association ?** → espace association (voir plus bas).
4. Le guide et la visite restent accessibles dans Aide (« Revoir le guide », « Revoir la visite »).

### Connexion (budget zéro)
- **Se connecter avec Apple** (obligatoire sur iOS dès qu'il y a Google ou Facebook, règle 4.8), **Google**, **Facebook**, et **code par e-mail** (lien magique ou code à 6 chiffres).
- Le **code par SMS coûte de l'argent** (Twilio, etc.) : implémente-le derrière un interrupteur de configuration `PHONE_OTP_ENABLED=false`. L'écran « numéro de téléphone » du prototype devient « adresse e-mail » tant que l'interrupteur est éteint. Le numéro de téléphone reste un champ de profil facultatif (utile pour WhatsApp), non vérifié.
- Le même bouton crée le compte s'il n'existe pas : quelqu'un qui se trompe de porte arrive quand même chez lui.

### Côté donateur (tous les écrans du prototype)
- **Accueil** : besoin du jour, catégories (fournitures, vêtements, hygiène, numérique, savoir-faire), prochain départ de colis selon le pays, suivis en cours.
- **Explorer** : liste et carte des associations (OpenStreetMap), filtres.
- **Fiche association** : trois onglets (Besoins, Présentation avec histoire, équipe, documents vérifiés par Lia, vidéo ; Actus). Bouton Suivre. Page « Pourquoi faire confiance ».
- **Offrir un objet** : type de geste → quoi (articles d'un besoin, quantités) → comment (selon le pays) → départs datés (colis groupé, valise, car) avec inscription à un départ → quand (créneau au point relais) → vérifier → **lien de suivi** (étapes : proposé, accepté, déposé, parti, arrivé, remis, photo de remerciement).
- **Donner de l'argent** : montant (suggestions selon la devise) → **contribution volontaire facultative** au fonctionnement de Lia (réglée à 0 par défaut, jamais précochée, montant séparé et clairement affiché ; le don va en entier à l'association) → paiement → confirmation avec anneau animé et reçu.
- **Parrainage mensuel** : scolarité d'un enfant, colis mensuel, soutien à une association. **Protection des enfants : jamais de photo d'enfant identifiable ni de nom complet** ; l'enfant est présenté par un prénom choisi avec lui, sa classe, ses progrès. Engagements à mettre en pause, modifier, arrêter.
- **Aider à plusieurs (collectes)** : une personne crée une collecte pour un besoin, la partage (WhatsApp, lien), les participations s'ajoutent au fil.
- **Bénévolat de compétences** (à distance ou sur place) : compétences, propositions de missions.
- **Actus et événements** : fil d'actualités, événements avec budget ligne par ligne, « Participer » ou « Sponsoriser », calendrier.
- **Moi** : total donné dans l'année et graphique par mois, engagements mensuels, suivis, événements, reçus, collectes, **bilan annuel** (image partageable), **inviter un proche**.
- **Messagerie** donateur et association, avec réponses rapides, envoi de photo, **signaler et bloquer** (obligatoire pour Apple 1.2 et Google, car il y a du contenu créé par les utilisateurs).
- **Notifications** : liste dans l'app et push. Au plus un push par jour, jamais entre 21 h et 8 h (heure locale).
- **Réglages** : profil, langue, pays, taille du texte, moyens de paiement, notifications, confidentialité (export de mes données, retrait des consentements), aide et FAQ, informations légales, se déconnecter, **supprimer mon compte dans l'app** (Apple 5.1.1(v) ; délai de 30 jours, les dons déjà faits restent acquis).

### Côté association (expérience séparée)
- **Pas d'inscription libre** : l'équipe Lia ajoute chaque association après une visite sur place.
- **Demande pour rejoindre** : formulaire de contact (nom, type, ville, responsable, téléphone WhatsApp, message) → confirmation qui explique la suite (appel sous 7 jours, visite, code par SMS).
- **Activation** : code d'invitation à 6 chiffres (envoyé par l'équipe, lié à la responsable, usage unique, expire en 14 jours) → la responsable se connecte (Google, Apple ou e-mail) → vérification des informations → charte en 7 engagements à accepter → guide association.
- **Au quotidien** : accueil association, propositions reçues (accepter, refuser avec motif, proposer un créneau), besoins (créer, modifier, clôturer), publier une actu ou un événement, dons reçus, justificatifs (photos de remise, reçus), remercier (modèles de messages), profil public, équipe (inviter un membre), réglages WhatsApp.
- **WhatsApp pour les associations peu équipées** : en V1, liens de partage `wa.me` et messages préremplis (gratuit). Un vrai robot WhatsApp (API Cloud de Meta) est prévu pour plus tard : prépare seulement l'interface dans le code.

### Circuit d'ajout d'une association (important)
Les associations ne s'inscrivent jamais seules. Le circuit :
1. **Demande** (formulaire dans l'app ou repérage par l'équipe) → statut `a_rappeler`.
2. **Appel** → statut `visite_prevue`.
3. **Visite sur place** : le relais Lia (qui n'a **pas** d'accès au back-office en V1) remplit une fiche de visite hors de l'app (Google Form) et envoie les photos. Un `admin` saisit ensuite la fiche dans le back-office : identité, adresse et point sur la carte, nombre de bénéficiaires, histoire en quelques phrases, photos des lieux (jamais d'enfant identifiable), photos des documents (récépissé de déclaration, agrément pour un orphelinat, pièce d'identité de la responsable), 3 ou 4 premiers besoins. Prévois un champ « visite faite par » et « date de visite ».
4. **Validation à deux regards** : le relais a vérifié sur place, l'`admin` relit et publie → badge « Vérifiée par Lia » avec la date.
5. **Remise des clés** : le back-office génère le code d'invitation à 6 chiffres et prépare un message WhatsApp (lien `wa.me` prérempli) à envoyer à la responsable.
6. **Compte géré par Lia** : si l'association n'a pas de smartphone ou ne veut pas utiliser l'app, elle reste « gérée » : l'équipe publie les besoins et confirme les réceptions à sa place (chaque action est marquée « publié par l'équipe Lia pour … » dans le journal d'audit). Elle peut prendre la main plus tard avec un code.
7. **Vérification qui expire** : le badge est valable 12 mois. Rappel dans le back-office 30 jours avant ; à l'échéance, le badge passe « à renouveler » (visible des donateurs) jusqu'à la nouvelle visite ou un appel vidéo.

### Back-office de l'équipe Lia (web)
- Un seul rôle en V1 : `admin` (connexion Google ou e-mail). Prévois le modèle de données pour ajouter d'autres rôles plus tard (par exemple `relais`), sans les construire.
- Utilisable sur ordinateur et sur téléphone (mise en page responsive).
- **Accompagnement** : pour chaque association, une petite liste de suivi des démarches où Lia l'aide (documents à jour, compte Mobile Money au nom de l'association, démarches en ligne, formation à l'app) avec statut et notes internes.
- Associations : créer, modifier, vérifier (documents, visite), publier (admin), générer et renvoyer un code d'invitation, passer en « compte géré », suspendre, suivre les dates d'expiration des vérifications.
- Demandes pour rejoindre : liste, statut (à rappeler, visite prévue, acceptée, refusée), notes.
- Besoins, actus et événements : modération.
- Départs de colis (France vers Bénin) : dates, points de dépôt, date limite, poids, statut du départ.
- Points relais (Cotonou) : horaires, créneaux.
- Dons en argent : suivi, validation des paiements manuels (voir 3.3), reversements aux associations.
- Signalements (messages, contenus) : traiter, bloquer.
- Statistiques simples : dons par mois et par pays, associations actives.
- Journal d'audit de toutes les actions admin.

### Pages web publiques (gratuites, hébergées)
- Mentions légales, CGU, politique de confidentialité, transparence (d'après les modèles du prototype, avec les `[crochets]` à remplir). **Ces URL sont obligatoires pour publier sur les stores.**
- Page de don `/don` (utilisée par iOS, voir 3.3).
- Pages de partage : collecte `/c/<code>`, invitation `/i/<code>`, association `/a/<slug>` (aperçu, puis bouton pour ouvrir l'app ou la télécharger).
- Formulaire de suppression de compte accessible sans l'app (exigé par Google Play).

---

## 3. La pile technique (gratuite)

### 3.1 Choix
- **Application mobile : Flutter** (Dart), un seul code pour iOS et Android.
  - État : Riverpod. Navigation : go_router (liens profonds pour `/c/`, `/i/`, `/a/`, suivi).
  - Traductions : `flutter_localizations` avec des fichiers ARB `fr` et `en`.
  - Carte : `flutter_map` avec les tuiles OpenStreetMap (attribution affichée, source de tuiles configurable pour changer plus tard).
  - Images : compression côté téléphone avant envoi (moins de 300 Ko), cache.
- **Backend : Supabase** (offre gratuite) : PostgreSQL avec sécurité par ligne (RLS) sur **toutes** les tables, Auth, Storage, Realtime (messagerie), Edge Functions (TypeScript/Deno) pour les paiements, les webhooks, les notifications et les tâches planifiées (`pg_cron`).
  - Limites gratuites à connaître : 2 projets, 500 Mo de base, 1 Go de fichiers, 50 000 utilisateurs actifs par mois, mise en pause après 7 jours sans activité. Prévois un projet `lia-dev` et un projet `lia-prod`.
- **Back-office : Flutter Web** dans le même dépôt, qui partage le paquet `lia_core` (modèles, accès aux données).
- **Pages web publiques** : site statique léger (HTML, CSS, un peu de TypeScript, sans framework lourd) hébergé gratuitement sur **Cloudflare Pages**. Le back-office y est aussi hébergé.
- **Notifications push** : Firebase Cloud Messaging (gratuit, iOS et Android). Firebase sert **uniquement** au push.
- **E-mails** (codes de connexion, reçus) : Resend (offre gratuite : environ 3 000 e-mails par mois, 100 par jour ; demande un nom de domaine vérifié). Alternative : Brevo (300 par jour gratuits). Branche-le comme serveur SMTP de Supabase Auth.
- **Erreurs et plantages** : Sentry (offre gratuite), désactivable.
- **Mesure d'audience** : aucune en V1 sauf consentement explicite (case décochée par défaut) ; si activée, événements anonymes stockés dans Supabase.
- **Intégration continue** : GitHub Actions (analyse, tests, construction Android et web). Les constructions iOS se font sur mon Mac.

### 3.2 Docker sur Mac
Objectif : n'importe qui peut cloner le dépôt et travailler avec `make setup` puis `make dev`.
- `docker-compose.yml` avec un conteneur **outils** : Flutter SDK, Supabase CLI, Node LTS, Deno. Il a accès au socket Docker pour que la Supabase CLI lance la pile locale (base, auth, storage, studio).
- Le **Makefile** expose des commandes simples, par exemple `setup`, `dev`, `db-reset`, `db-seed`, `test`, `lint`, `admin`, `web`, `build-android`, `gen` (génération de code).
- Limite à m'expliquer clairement : **le simulateur iOS et l'émulateur Android tournent sur le Mac, pas dans Docker.** Il faut donc aussi Flutter et Xcode installés sur le Mac pour lancer l'app sur un téléphone ou un simulateur. Écris `docs/INSTALL_MAC.md` pas à pas (Homebrew, Docker Desktop ou OrbStack gratuit en usage personnel, Flutter, Xcode, CocoaPods, Android Studio).
- Les fichiers de configuration Firebase et les clés sont montés depuis des fichiers ignorés par Git.

### 3.3 Paiements (le point le plus délicat)
Construis une interface `PaymentProvider` avec trois implémentations interchangeables par configuration :
1. **Manuel (par défaut, gratuit, utilisable dès le premier jour)** : l'app affiche le numéro Mobile Money de Lia ou de l'association et une référence unique ; le donateur paie depuis son téléphone puis envoie la capture ou le numéro de transaction ; l'équipe valide dans le back-office ; le donateur reçoit la confirmation et le reçu.
2. **FedaPay** (Bénin : MTN, Moov, Celtiis, cartes ; Togo : Moov, T-Money ; Visa et Mastercard partout). Paiement créé côté serveur (Edge Function), confirmation **uniquement** par webhook signé, jamais par le téléphone.
3. **KKiaPay** (alternative : Bénin, Togo, Côte d'Ivoire, Sénégal…).
4. **HelloAsso** (dons par carte depuis la France et l'Europe) : l'association française qui porte Lia reçoit ces dons via l'API de paiement HelloAsso (aucun frais pour l'association ; HelloAsso propose au donateur sa propre contribution volontaire, qu'il faut laisser visible et expliquer). Confirmation par notification serveur, jamais par le téléphone.

Choix automatique selon le pays du donateur : Europe → HelloAsso ; Bénin et Togo → FedaPay (ou KKiaPay) ; sinon ou si le prestataire n'est pas configuré → mode manuel.

**Contribution volontaire à Lia** : montant séparé du don, enregistré à part (table dédiée), affiché séparément sur le reçu et dans la page Transparence. Jamais précochée.

Règles des stores (vérifiées, à respecter) :
- **iOS** : Apple n'autorise les dons dans l'app que pour des organismes à but non lucratif approuvés par Apple (règles 3.2.1(vi) et 3.2.2(iv)). Donc sur iOS, **le don en argent s'ouvre dans Safari** sur la page web `/don` (avec un jeton de session), puis on revient dans l'app par lien profond. L'écran paiement du prototype contient déjà ce texte pour iOS.
- **Android** : les dons et les biens physiques n'ont pas à passer par la facturation Google Play. Utilise la même page web (ouverte dans un onglet Chrome personnalisé) pour n'avoir qu'un seul flux de paiement.
- Les objets et l'envoi de colis ne passent pas par un paiement dans l'app : les frais d'envoi s'affichent à titre informatif et se règlent au point de dépôt.
- **Parrainage mensuel** : le Mobile Money ne permet généralement pas le prélèvement automatique. Chaque mois : rappel (push et e-mail) avec un lien de paiement en un geste. Si le prestataire propose la carte enregistrée, utilise-la.

**Questions à me poser avant de coder la partie réelle des paiements** (le mode manuel peut avancer sans réponse) :
- Décision déjà prise : **une association loi 1901 française porte Lia** et encaisse les dons venus d'Europe (HelloAsso), puis reverse aux associations béninoises selon une convention. Une association sœur au Bénin pourra être créée plus tard. Demande-moi seulement si l'association française est déclarée et si les comptes HelloAsso et bancaire existent.
- Décision déjà prise : **Lia ne prélève rien sur les dons** (0 %). Le fonctionnement est financé par la contribution volontaire, les cotisations et du mécénat. Remplace `[à définir]` dans les pages légales par cette règle.
- FedaPay ou KKiaPay : je dois vérifier leurs frais et ouvrir un compte marchand (pièces demandées : statuts de la structure, pièce d'identité, compte de réception).

### 3.4 Données (à concevoir proprement, avec migrations SQL versionnées)
Au minimum : profils (rôle `donor`, `org_member`, `admin` ; langue, pays, taille du texte, consentements, date de suppression demandée), associations (statut `invited`, `active`, `suspended`, vérifications, documents), membres d'association, codes d'invitation, demandes pour rejoindre, catégories, besoins et articles (quantité voulue et reçue), propositions d'objets (statuts du suivi), départs de colis et inscriptions, points relais et créneaux, dons en argent et paiements (prestataire, référence, statut, webhooks bruts), parrainages et échéances, collectes et participations, missions de bénévolat et compétences, actus, événements et participations, abonnements (suivre une association), conversations et messages, signalements et blocages, notifications, reçus, journal d'audit.

- RLS partout, avec des tests (pgTAP) qui prouvent qu'un donateur ne voit pas les données d'un autre et qu'une association ne modifie que les siennes.
- Fichiers privés (justificatifs, pièces) dans des compartiments privés avec URL signées.
- Données de démonstration (seed) reprises du prototype : les 5 associations, leurs besoins, actus, événements, départs, points relais. Marquées « démo », faciles à effacer avant la mise en production.

---

## 4. Conformité (stores et loi)

### Apple App Store
- Se connecter avec Apple (4.8), suppression du compte dans l'app (5.1.1(v)), mode sans compte (5.1.1), dons hors de l'app (3.2.2(iv)), signalement et blocage des contenus (1.2), pas d'achats intégrés pour les biens physiques (3.1.3(e)).
- Manifeste de confidentialité (`PrivacyInfo.xcprivacy`), fiche « confidentialité de l'app » remplie d'après ce que l'app collecte vraiment.
- Textes d'autorisation (notifications, photos, appareil photo) clairs, en FR et EN.

### Google Play
- Formulaire « Sécurité des données », URL de politique de confidentialité, suppression de compte dans l'app **et** depuis le web, public cible 18 ans et plus, déclaration des contenus générés par les utilisateurs.

### Loi
- Bénin : Code du numérique (loi 2017-20), déclaration auprès de l'APDP. France et UE : RGPD (consentements décochés par défaut, export et suppression des données, durées de conservation).
- **Les pages légales sont des modèles** : garde les `[crochets]` et ajoute en haut « à faire relire par un juriste ». N'invente pas de numéro d'enregistrement.
- **Reçus fiscaux en France** : n'affiche aucune promesse de réduction d'impôt.

Écris `docs/STORES.md` : checklist complète de publication, captures d'écran à produire, textes de fiche en FR et EN, et ce que je dois faire moi-même (comptes, paiements des comptes, déclarations).

---

## 5. Qualité

- Architecture par fonctionnalités (`features/<nom>/data|domain|ui`), paquet partagé `lia_core`.
- Tests : unitaires (logique, formats de numéros et de montants, conversion EUR et F CFA), widgets (écrans clés), intégration (parcours : créer un compte, découvrir sans compte puis aider, offrir un objet depuis la France, don en argent en mode manuel, activation d'une association, publication d'un besoin), RLS (pgTAP), Edge Functions (Deno test).
- Accessibilité : libellés pour les lecteurs d'écran, zones tactiles d'au moins 48 px, contrastes AA, texte agrandi sans débordement (teste les 3 niveaux sur un petit écran de 320 px de large).
- Hors connexion : l'accueil et les suivis s'affichent depuis le cache ; message clair et bouton « Réessayer » quand le réseau manque (fréquent au Bénin).
- Performances : app légère (cible moins de 30 Mo), images compressées, listes paginées.
- `flutter analyze` sans avertissement, formatage automatique, CI verte.

---

## 6. Ordre de travail (avec point d'étape à la fin de chaque phase)

1. **Fondations** : dépôt, Docker, Makefile, Supabase local, structure Flutter (mobile, admin, core), thème et jetons, polices, illustrations, traductions, CI. `docs/ECRANS.md`, `docs/ACCES.md`, `docs/INSTALL_MAC.md`.
2. **Base de données** : schéma, RLS, tests, données de démo.
3. **Entrée** : splash, langue et pays, écran de valeur, guide, connexion (Google et e-mail d'abord, Apple et Facebook quand les accès sont prêts), mode sans compte, profil, notifications, visite guidée.
4. **Donateur** : accueil, explorer et carte, fiche association, offrir un objet (tous les pays), départs, suivi.
5. **Argent** : paiement manuel de bout en bout, contribution volontaire, reçus, puis HelloAsso et FedaPay (ou KKiaPay) quand les comptes existent.
6. **Aider autrement** : parrainage, collectes, bénévolat, actus et événements, calendrier.
7. **Moi et réglages** : tableau de bord, bilan, inviter, messagerie (temps réel, signaler, bloquer), réglages, confidentialité, suppression du compte.
8. **Association** : demande pour rejoindre, activation, charte, guide, tous les écrans du quotidien.
9. **Back-office** complet (rôle `admin`), avec le circuit d'ajout des associations, le compte géré, l'expiration des vérifications et le suivi d'accompagnement.
10. **Pages web** : légales, `/don`, partages, suppression de compte.
11. **Notifications** : push web (Firebase Cloud Messaging + service worker), e-mails (Resend) comme canal de secours principal, rappels mensuels, heures calmes.
12. **Finitions et PWA** : manifeste PWA, icônes, mode hors connexion, test de performance sur réseau lent, animations, accessibilité, tests de bout en bout, relecture de tous les textes FR et EN contre le prototype. Écran « Installer Lia sur votre téléphone ».
13. **Mise en production (web)** : Cloudflare Pages, nom de domaine, projet Supabase `lia-prod`, `docs/MISE_EN_PROD.md` pas à pas. Repoussé à « plus tard » : Codemagic, TestFlight, signature Android, fiches des stores (`docs/STORES.md`).

> **Mise à jour du 2026-12-01 : lancement web-first (PWA).** Les phases 11, 12 et 13 ci-dessus remplacent l'ancien plan (voir `docs/DECISIONS.md`). Les phases 1 à 10 sont inchangées. Les apps natives iOS et Android viennent plus tard.

<details><summary>Ancien plan des phases 11 à 13 (conservé pour mémoire)</summary>

11. **Notifications** : push, e-mails, rappels mensuels, heures calmes.
12. **Finitions** : animations, accessibilité, hors connexion, tests de bout en bout, relecture de tous les textes FR et EN contre le prototype.
13. **Mise en production** : projet Supabase `lia-prod`, domaines, signature Android, construction iOS sur mon Mac, fiches des stores, `docs/MISE_EN_PROD.md` pas à pas.

</details>

---

## 7. Définition de « clé en main »

La V1 est terminée quand :
- `make setup` puis `make dev` fonctionnent sur un Mac neuf en suivant `docs/INSTALL_MAC.md` ;
- l'app tourne sur simulateur iOS et émulateur Android, en français et en anglais, en clair et en sombre, aux 3 tailles de texte ;
- tous les écrans de `docs/ECRANS.md` sont cochés « implémenté » et « testé » ;
- un don en argent (mode manuel), un don d'objet depuis la France (inscription à un départ) et depuis Cotonou (point relais), un parrainage, une collecte et l'activation d'une association marchent de bout en bout, back-office compris ;
- la CI est verte ;
- `README.md` (en français) explique le projet, l'architecture, les commandes et où trouver chaque document ;
- `docs/ACCES.md` montre ce qui reste à faire de mon côté, et `docs/STORES.md` et `docs/MISE_EN_PROD.md` me permettent de publier seule.

Commence par la phase 1. Avant d'écrire du code, montre-moi ton plan de la phase 1 et la liste des accès dont tu auras besoin au fil du projet, avec pour chacun le moment où il deviendra nécessaire.
