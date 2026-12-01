# Photos (provisoires)

Huit photos servent de **remplaçantes** en attendant les vraies photos des associations. Elles habillent la page d'une association et la carte « À la une » d'Explorer.

## Ce qui est vrai
- Elles viennent d'un lot fourni par l'équipe. **Leur origine et les droits de diffusion ne sont pas confirmés.** Le dépôt et le site sont publics : à remplacer avant tout lancement public, ou à faire valider.
- Les originaux ne sont **pas** dans Git. Seules les versions retouchées (WebP, 960 px max, environ 720 Ko en tout) le sont : `packages/lia_core/assets/photos/`.
- Retouche : recadrage, teinte chaude vers les couleurs de la marque, noirs et blancs adoucis (`tools/prepare-photos.py`).

## Protection de l'enfance (règle absolue)
Aucune photo d'enfant identifiable : ni de face, ni de profil, ni floutée. Pas de nom complet. Les huit photos retenues montrent des lieux, des objets et des mains. Les vraies photos suivront la même règle, avec consentement écrit de l'association.

## Remplacer par de vraies photos
1. Déposer l'original (hors Git) et ajuster `PHOTOS` dans `tools/prepare-photos.py` (nom, recadrage).
2. `python3 tools/prepare-photos.py` régénère les WebP.
3. Rattacher la photo à l'association dans `demo_data.dart` (`photo: LiaPhoto.…`), ou, plus tard, via Supabase.

Sans photo, la page retombe sur le bloc mangue avec les objets illustrés.
