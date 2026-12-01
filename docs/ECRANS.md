# Écrans de Lia

Liste de tous les écrans du prototype (`docs/lia-prototype.html`, tableau `J`), avec leur route Flutter.
On coche « Implémenté » quand l'écran est construit avec les vrais textes, « Testé » quand un test de widget ou d'intégration le couvre.

- Les routes `/a/:slug`, `/c/:code` et `/i/:code` sont aussi des liens profonds (pages web de partage en phase 10).
- `/org/...` : espace association (accessible seulement aux membres d'une association).
- Deux écrans du prototype sont **abandonnés** car remplacés par le circuit « demande pour rejoindre » : `assoInscription` (inscription libre) et `assoPending` (demande en cours).

## Côté donateur

### Entrer

| Écran (prototype) | Nom | Route Flutter | Implémenté | Testé |
|---|---|---|---|---|
| `splash` | Bienvenue multilingue | `/splash` | [x] | [x] |
| `langue` | Langue, pays, lecture | `/language` | [x] | [x] |
| `welcome` | Bienvenue | `/welcome` | [x] | [x] |
| `guide` | Guide avant inscription | `/guide` | [x] | [x] |
| `connexion` | Connexion | `/sign-in` | [x] | [x] |
| `otp` | Code SMS | `/sign-in/code` | [x] | [x] |
| `profilSetup` | Faisons connaissance | `/sign-in/profile` | [x] | [x] |
| `permissions` | Notifications et choix | `/sign-in/notifications` | [x] | [x] |
| (ajout web) | Installer Lia sur votre téléphone | `/install` | [x] | [x] |

### Découvrir

| Écran (prototype) | Nom | Route Flutter | Implémenté | Testé |
|---|---|---|---|---|
| `accueil` | Accueil | `/home` | [ ] | [ ] |
| `notifs` | Notifications | `/notifications` | [ ] | [ ] |
| `explorer` | Explorer (liste ; la carte arrive ensuite) | `/explore` | [x] | [x] |
| `orga` | Fiche association (besoins et présentation ; actus à venir) | `/a/:slug` | [x] | [x] |
| `confiance` | Comment on vérifie | `/trust` | [x] | [x] |

### Offrir un objet

Le parcours « Offrir un objet » est un seul écran (`/a/:slug/give`) qui enchaîne les étapes Quoi, Comment, Départ ou Quand, Vérifier : « Modifier » et le bouton retour ne perdent rien. Les routes de la colonne ci-dessous sont celles du prototype ; ici, elles correspondent aux étapes.

| Écran (prototype) | Nom | Route Flutter | Implémenté | Testé |
|---|---|---|---|---|
| `typegeste` | Comment aider ? | `/a/:slug/help` | [x] | [x] |
| `quoi` | Objet · Quoi ? | `/a/:slug/give/what` | [x] | [x] |
| `comment` | Objet · Comment ? | `/a/:slug/give/how` | [x] | [x] |
| `envois` | Objet · Départ | `/a/:slug/give/departures` | [x] | [x] |
| `envoi` | Objet · Dépôt | `/a/:slug/give/drop-off` | [x] | [x] |
| `voyage` | Objet · Votre séjour | `/a/:slug/give/trip` | [x] | [x] |
| `quand` | Objet · Quand ? | `/a/:slug/give/when` | [x] | [x] |
| `verifier` | Objet · Vérifier | `/a/:slug/give/review` | [x] | [x] |
| `lien` | Le lien est fait (écran prêt avec un exemple ; branché au vrai parcours en 4b) | `/a/:slug/give/done` | [ ] | [x] |
| `suivi` | Suivi | `/tracking/:id` | [ ] | [ ] |
| `calendrier` | Calendrier des envois | `/departures` | [ ] | [ ] |

### Aider autrement

| Écran (prototype) | Nom | Route Flutter | Implémenté | Testé |
|---|---|---|---|---|
| `parrainer` | Chaque mois · Choix | `/monthly` | [ ] | [ ] |
| `parrainMontant` | Chaque mois · Montant | `/monthly/amount` | [ ] | [ ] |
| `parrainOk` | Chaque mois · Merci | `/monthly/thanks` | [ ] | [ ] |
| `benevolat` | Donner du temps | `/volunteer` | [ ] | [ ] |
| `collecte` | Lancer une collecte | `/c/new` | [ ] | [ ] |
| `collectePage` | Page de la collecte | `/c/:code` | [ ] | [ ] |

### Actus

| Écran (prototype) | Nom | Route Flutter | Implémenté | Testé |
|---|---|---|---|---|
| `actus` | Actus | `/news` | [ ] | [ ] |
| `event` | Événement | `/events/:id` | [ ] | [ ] |

### Mon espace

| Écran (prototype) | Nom | Route Flutter | Implémenté | Testé |
|---|---|---|---|---|
| `moi` | Moi · mon espace | `/me` | [ ] | [ ] |
| `bilan` | Votre année avec Lia | `/me/year` | [ ] | [ ] |
| `inviter` | Inviter un proche | `/me/invite` | [ ] | [ ] |
| `messages` | Messages | `/messages` | [ ] | [ ] |
| `chat` | Conversation | `/messages/:id` | [ ] | [ ] |
| `reglages` | Réglages | `/settings` | [ ] | [ ] |
| `editProfil` | Mon profil | `/settings/profile` | [ ] | [ ] |
| `langueSet` | Langue | `/settings/language` | [ ] | [ ] |
| `texteSet` | Taille du texte | `/settings/text-size` | [ ] | [ ] |
| `paysSet` | Pays et devise | `/settings/country` | [ ] | [ ] |
| `paiementsSet` | Moyens de paiement | `/settings/payments` | [ ] | [ ] |
| `notifSet` | Notifications | `/settings/notifications` | [ ] | [ ] |
| `confid` | Confidentialité | `/settings/privacy` | [ ] | [ ] |
| `aide` | Aide et contact | `/help` | [ ] | [ ] |

### Informations légales

| Écran (prototype) | Nom | Route Flutter | Implémenté | Testé |
|---|---|---|---|---|
| `mentions` | Mentions légales | `/legal/notice` | [ ] | [ ] |
| `cgu` | Conditions d'utilisation | `/legal/terms` | [ ] | [ ] |
| `privacy` | Politique de confidentialité | `/legal/privacy` | [ ] | [ ] |
| `transparence` | Où va votre argent | `/legal/transparency` | [ ] | [ ] |

## Côté association

### Rejoindre Lia

| Écran (prototype) | Nom | Route Flutter | Implémenté | Testé |
|---|---|---|---|---|
| `assoEntry` | Espace association | `/association` | [x] | [x] |
| `assoContact` | Demande pour rejoindre | `/association/join` | [x] | [x] |
| `assoContactOk` | Demande envoyée | `/association/join/sent` | [x] | [x] |
| `assoActivation` | Activer mon espace | `/association/activate` | [ ] | [ ] |
| `assoVerifInfos` | Vérifier nos informations | `/association/activate/check` | [ ] | [ ] |
| `assoCharte` | Charte de l'association | `/association/activate/charter` | [ ] | [ ] |
| `guideAsso` | Guide association | `/association/guide` | [ ] | [ ] |

### Au quotidien

| Écran (prototype) | Nom | Route Flutter | Implémenté | Testé |
|---|---|---|---|---|
| `assoHome` | Accueil association | `/org` | [ ] | [ ] |
| `assoPropositions` | Propositions reçues | `/org/offers` | [ ] | [ ] |
| `propDetail` | Détail d’une proposition | `/org/offers/:id` | [ ] | [ ] |
| `assoBesoins` | Nos besoins | `/org/needs` | [ ] | [ ] |
| `publier` | Publier un besoin | `/org/needs/new` | [ ] | [ ] |
| `publieOk` | Besoin publié | `/org/needs/published` | [ ] | [ ] |

### Argent et remerciements

| Écran (prototype) | Nom | Route Flutter | Implémenté | Testé |
|---|---|---|---|---|
| `assoDons` | Dons reçus | `/org/donations` | [ ] | [ ] |
| `justif` | Envoyer une facture | `/org/donations/:id/receipt` | [ ] | [ ] |
| `remercier` | Dire merci | `/org/thanks` | [ ] | [ ] |

### Événements et profil

| Écran (prototype) | Nom | Route Flutter | Implémenté | Testé |
|---|---|---|---|---|
| `assoEvent` | Créer un événement | `/org/events/new` | [ ] | [ ] |
| `assoProfil` | Profil association | `/org/profile` | [ ] | [ ] |
| `assoPage` | Présentation | `/org/profile/page` | [ ] | [ ] |
| `assoEquipe` | Équipe | `/org/team` | [ ] | [ ] |
| `assoWhatsapp` | Lia sur WhatsApp | `/org/whatsapp` | [ ] | [ ] |

## Écrans ajoutés par le cahier des charges (absents du prototype)

| Écran | Route | Implémenté | Testé |
|---|---|---|---|
| Visite guidée de l'accueil (surcouche) | `/home?tour=1` | [x] | [x] |
| Connexion par e-mail (remplace le numéro tant que `PHONE_OTP_ENABLED=false`) | `/sign-in/email` | [x] | [x] |
| Invitation d'un proche (arrivée par lien) | `/i/:code` | [ ] | [ ] |
| Signaler un message ou un contenu | feuille sur `/messages/:id` | [ ] | [ ] |
| Bloquer une personne | feuille sur `/messages/:id` | [ ] | [ ] |
| Supprimer mon compte | `/settings/delete-account` | [ ] | [ ] |
| Exporter mes données | `/settings/privacy/export` | [ ] | [ ] |
| Mes engagements mensuels (pause, modifier, arrêter) | `/me/monthly` | [ ] | [ ] |
| Mes reçus | `/me/receipts` | [ ] | [ ] |
| Paiement manuel (numéro Mobile Money, référence, preuve) | `/donate/manual/:id` | [ ] | [ ] |
| Retour du paiement web (`/don`) | `/donate/return` | [ ] | [ ] |
| Hors connexion (message et « Réessayer ») | composant partagé | [ ] | [ ] |
| Choix du fon (assistant audio annoncé, inactif) | feuille sur `/language` | [x] | [x] |

## Back-office de l'équipe Lia (web, rôle `admin`)

| Écran | Route | Implémenté | Testé |
|---|---|---|---|
| Connexion admin | `/login` | [ ] | [ ] |
| Tableau de bord et statistiques | `/` | [ ] | [ ] |
| Demandes pour rejoindre | `/requests` | [ ] | [ ] |
| Associations (liste, expirations) | `/orgs` | [ ] | [ ] |
| Fiche association (visite, documents, publication, code, compte géré, suspension) | `/orgs/:id` | [ ] | [ ] |
| Accompagnement d'une association | `/orgs/:id/support` | [ ] | [ ] |
| Besoins, actus, événements (modération) | `/moderation` | [ ] | [ ] |
| Départs de colis | `/departures` | [ ] | [ ] |
| Points relais et créneaux | `/relay-points` | [ ] | [ ] |
| Dons en argent, paiements manuels, reversements | `/donations` | [ ] | [ ] |
| Signalements | `/reports` | [ ] | [ ] |
| Journal d'audit | `/audit` | [ ] | [ ] |

## Pages web publiques

| Page | Adresse | Implémenté | Testé |
|---|---|---|---|
| Mentions légales | `/mentions-legales` | [ ] | [ ] |
| Conditions d'utilisation | `/cgu` | [ ] | [ ] |
| Politique de confidentialité | `/confidentialite` | [ ] | [ ] |
| Transparence | `/transparence` | [ ] | [ ] |
| Don en argent (ouvert depuis l'app) | `/don` | [ ] | [ ] |
| Collecte | `/c/<code>` | [ ] | [ ] |
| Invitation | `/i/<code>` | [ ] | [ ] |
| Association | `/a/<slug>` | [ ] | [ ] |
| Suppression de compte sans l'app | `/supprimer-mon-compte` | [ ] | [ ] |
