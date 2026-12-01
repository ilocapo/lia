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
