# La marque Lia dans l'app

Source : le brand book v2 (décembre 2026) et son kit (logos, motif, polices, `tokens.json`).
Ce fichier dit comment la marque est appliquée dans le code et ce qu'il ne faut pas casser.

## Couleurs (`packages/lia_core/lib/src/theme/lia_colors.dart`)

| Nom du brand book | Valeur | Jeton | Usage |
|---|---|---|---|
| Mangue | `#F5B02E` | `sun` | Boutons, icônes, onglet actif. La signature : sur les actions et les repères, pas partout. |
| Brun nuit | `#1F1B16` | `ink`, `onSun` | Textes, logo sur clair, fond du mode sombre. |
| Crème | `#FBF6EA` | (motif, logo en sombre) | Le brand book en fait le fond de l'app. **Décision de l'équipe du 1er décembre 2026 : le fond de l'app est blanc** (`paper` = `#FFFFFF`). La crème reste pour le motif (bienvenue, « Le lien est fait ») et les moments spéciaux. |
| Vert espoir | `#2E7D5B` | `ok` | Réussite, « le lien est fait », badge « Vérifiée ». |
| Terre cuite | `#BF4126` | `err` | Avertissements doux. Jamais pour culpabiliser. |
| Sable | `#E8DFCB` | `line` | Filets, fond des barres de progression. |
| Gris chaud | `#6B6252` | `muted` | Textes secondaires. |
| Ocre | `#8A5A00` | `link` | Jaune pour du texte : liens, onglet actif. |

- **Jamais de jaune sur le fond clair** (texte ou logo) : trop pâle. Brun nuit ou ocre à la place.
- Mode sombre : fond `#17140F`, cartes `#26211A`, logo en mangue (`LiaColors.logo`).
- Contrastes : au moins 4,5:1 partout. Le test `packages/lia_core/test/brand_contrast_test.dart` le vérifie.

## Polices (`packages/lia_core/assets/fonts`)

- **Baloo 2** (700 et 800) pour les titres et les boutons.
- **DM Sans** (variable) pour tout le reste.
- Les deux sont sous licence SIL OFL (fichiers `OFL-*.txt` à côté).
- Texte courant : **17 px** en taille normale, 20 px en « grand », 26 px en « très grand ». `LiaText.body` met à l'échelle une fois (`bodyScale`) ; les facteurs sont dans `TextSizeLevel`.
- Zones à toucher : 48 px minimum.

## Logo, motif, icône

- **Logo** : `LiaLogo` (le nœud) et sa version épaisse pour les petits formats (`Knot` choisit tout seul). Tracés dans `lia_brand_paths.dart`, générés depuis le kit. Zone de respect : la hauteur du point du « i ». Jamais déformé, incliné, avec ombre, jaune sur crème, en contour seul, ni sur un fond chargé.
- **Motif** : `LiaMotif` (tuiles dans `assets/brand/`). Toujours ton sur ton. Très discret derrière du texte, un peu plus présent sur les bandeaux et l'écran de bienvenue, jamais derrière un petit texte.
- **Icône de l'app** : lettres « lia » mangue sur brun nuit (`apps/mobile/web/icons`, générées depuis `lia-icone-epais-mangue.svg`).
- **Icônes** : les 12 du kit (`svg/icones/`), en trait de 2 px sur une grille de 24, extrémités rondes, une idée par icône, toujours avec son mot. Code : `LiaBrandIcons` (tracés générés, `lia_brand_icons.dart`), `LiaBrandIcon` (le trait) et `LiaIconTile` (sur carré mangue aux coins doux). Trois icônes ajoutées par l'app dans le même trait, absentes du kit : Partager (iOS), Ajouter à l'écran d'accueil, Menu. Les autres icônes de l'app (Phosphor, `LiaIconPaths`) restent en attendant que le kit les couvre.
- **Partage** : `apps/mobile/web/og-image.png` (1200×630) pour les aperçus de lien ; l'adresse est remplie au build depuis `PUBLIC_WEB_URL`.
- **E-mails** : `supabase/templates/sign_in_code.html` suit la marque (crème, brun nuit, code mangue ; les clients mail ne chargent pas Baloo 2, Trebuchet MS le remplace).

## Illustrations (`packages/lia_core/assets/illustrations`)

- 15 objets du kit (`svg/objets`) en mangue, brun nuit et crème : ballon, cahier, cartable, colis, couverture, étiquette, jeu, linge et savon, livre, lunettes, ordinateur, sandales, t-shirt, trousse, valise. Trois versions « lien » (cahier, cartable, colis) où le fil forme l'infini. Code : `LiaIllustration`. Les anciens noms de la base (`hygiene`, `numerique`, `savoir`, `mains`) pointent vers le dessin le plus proche (`LiaIllustration.fromName`).
- Le guide : `GuidePanel(1…5)`, les cinq panneaux de `guide-5-etapes.svg` (le fil court de l'un à l'autre). Les panneaux 1 et 5 sont utilisés ; les panneaux 2, 3 et 4 attendent un emploi.
- Sources SVG dans `assets/illustrations/src` (non embarquées dans l'app). Les images de l'app en sont tirées : `tools/render-illustrations.js` (Playwright), puis conversion en WebP sans perte.
- Règle des photos : voir plus haut. Une illustration n'est jamais un enfant.

## Éviter l'effet « fait par une IA »

Retour de l'équipe du 1er décembre 2026 : l'app faisait trop générique. Règles qui en découlent :

- **Une carte, pas dix.** Pas de pile de cartes blanches à bord fin et pastille d'icône. Une liste se fait avec un simple filet entre les lignes. Une carte (en mangue) est réservée au seul élément à mettre en avant (le premier résultat, « Offrir un objet », le besoin du jour).
- **Les objets sont posés sur la page**, un peu de travers (`LiaObject`), sans tuile derrière. `IllustrationPlate` n'est plus utilisé dans les listes.
- **Pas d'encadré gris avec un « i »**, pas de sous-titre sous chaque titre. Si une information compte, elle va dans la phrase qui la porte.
- **Un écran ne ressemble pas au précédent.** Un grand chiffre (le nombre qui manque), une grande illustration qui déborde, une phrase en grand : on varie.
- **Le motif seulement à deux endroits** : l'écran de bienvenue et « Le lien est fait ». Pas de papier peint sur les cartes ni les bandeaux.
- **Des mots de personnes** : la phrase de la responsable (le champ « note » d'un besoin) en grand, signée de son nom. Des chiffres qui ne sont pas tous ronds.
- **Pas de compteur « Étape 3 sur 4 »** quand la barre du haut le dit déjà.
- **La mention de démonstration** (sans base de données) est une ligne discrète en bas de page.

## Structure des écrans

Le brand book sert à appliquer le style. La structure des écrans (onglets, accueil, parcours) suit le prototype du projet (`docs/lia-prototype.html`) et `docs/ECRANS.md`, pas les maquettes du brand book.

## Voix

Chaleureuse, simple, jamais culpabilisante. On vouvoie. Phrases courtes, mots du quotidien, une idée par écran. Jamais de pression, pas de « besoin urgent » pour faire peur (le mot « Urgent » a été remplacé par « Prioritaire »), on ne montre jamais un enfant comme une victime.

## Photos

Des mains, des objets, des lieux. Jamais de visage d'enfant (même flouté ou de profil), jamais de nom complet (« un élève » non plus), jamais de misère mise en scène. Toute photo est validée par l'équipe Lia avant publication.

## Mouvement

Doux (courbes qui ralentissent, jamais de rebond brusque), court (200 ms un bouton, 350 ms un changement d'écran, 1,8 s le nœud), utile, optionnel (« réduire les animations » : tout devient un fondu). Courbe : `cubic-bezier(0.2, 0.8, 0.2, 1)`. « Le lien est fait » : le nœud se dessine en vert, 1,2 s.

## Ce qui reste à construire (brand book, page 20)

1. Illustrations d'accompagnement (pages vides, remerciements) : les objets du kit sont en place, pas encore les scènes.
2. Écrans de la phase 4 : Explorer, fiche association, « Offrir un objet ».
3. Pages web publiques (don, partage, légal).
4. Modèles d'e-mail et de notification.
5. Relecture des textes FR et EN par des locuteurs.
