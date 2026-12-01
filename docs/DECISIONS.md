# Décisions

Une entrée par décision importante : contexte, décision, conséquences, limites.

## 2026-12-01 — Lancement web-first (PWA installable)

### Contexte
- Budget zéro : pas de compte Apple Developer (99 $/an) ni Google Play (25 $) au lancement.
- Flutter est conservé (`apps/mobile`, `packages/lia_core`) : même code, compilé en Flutter Web.
- Le don se fait déjà dans le navigateur : la contrainte Apple « don dans Safari » ne se pose plus.

### Décision
Lia sort d'abord en **application web installable (PWA)**, hébergée sur Cloudflare Pages (gratuit).
Les apps natives iOS et Android viennent plus tard, quand il y aura du budget. Aucun code natif n'est supprimé.

### Conséquences sur le plan
- Phases 1 à 10 : inchangées.
- Phase 11 : push web (Firebase + service worker) et e-mails (Resend, canal de secours principal pour les rappels).
- Phase 12 : manifeste PWA, icônes, mode hors connexion, test de performance sur réseau lent.
- Phase 13 : Cloudflare Pages, domaine, Supabase `lia-prod`. Codemagic, TestFlight, signature Android et fiches des stores sont repoussés à « plus tard ».
- Nouvel écran : « Installer Lia sur votre téléphone ».
- Détail de l'ancien plan conservé dans `docs/PROMPT_LIA_V1.md`.

### Limites connues
- iPhone : pas de bouton d'installation (Partager > Sur l'écran d'accueil).
- Push iOS : fonctionne seulement si l'app est ajoutée à l'écran d'accueil ; à tester sur un vrai iPhone en France.
- Pas de présence dans les stores.
- Flutter Web est lourd au premier chargement (public au Bénin et au Togo, connexions lentes) : mesure et optimisation prévues en phase 12.

## 2026-12-01 — Le brand book fixe le style, pas la structure

### Décision
Le brand book (v2) et son kit sont appliqués pour le **style** : couleurs, polices, logo, motif, icônes, illustrations, voix, accessibilité. La **structure des écrans** (onglets, accueil, parcours) continue de suivre le prototype du projet (`docs/lia-prototype.html`) et `docs/ECRANS.md`. Les maquettes du brand book (quatre onglets, accueil « Que souhaitez-vous faire ? ») sont des illustrations de style, pas des écrans à reproduire.

### Conséquence
Les onglets restent Accueil, Explorer, « + », Actus, Moi. Voir `docs/MARQUE.md`.

## 2026-12-01 — Fond de l'app en blanc

### Contexte
Le brand book (page 6) donne la crème `#FBF6EA` comme fond de l'app, « jamais blanc cru ». Après comparaison côte à côte (crème en haut, blanc en bas), l'équipe a préféré le blanc : plus net, la mangue ressort davantage, moins de « beige ».

### Décision
`LiaColors.light.paper` passe à `#FFFFFF`. Le mode sombre, les couleurs de marque, le motif et le logo ne changent pas. Les écrans de bienvenue et « Le lien est fait » gardent le motif sur crème. La barre du navigateur, l'écran de chargement et l'e-mail du code passent aussi en blanc.

### Conséquences
- Ce choix s'écarte du brand book : à signaler à la personne qui le tient à jour.
- Les cartes blanches se distinguent moins du fond : elles gardent leur fin bord sable. La refonte « moins de cartes » limite ce point.
- Retour en arrière : remettre `paper` à `#FBF6EA` dans `lia_colors.dart` (et les 4 fichiers web listés dans le journal).

