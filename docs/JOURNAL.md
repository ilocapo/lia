# Journal

Une ligne par phase : ce qui est fait, ce qui reste.

| Date | Phase | Fait | Reste |
|---|---|---|---|
| 2026-09-29 | 1. Fondations | Tout tourne dans Docker (seul OrbStack est installé sur le Mac) via `./lia <commande>` et le Makefile. Image outils : Flutter 3.47.5, Supabase CLI 2.118.0, Node 24, Deno 2.9.7 ; image Android séparée (amd64). Supabase local qui démarre. Espace de travail Dart : `apps/mobile` (iOS, Android, web), `apps/admin` (web), `packages/lia_core`. Thème clair et sombre avec les jetons, courbes et durées, 3 tailles de texte (×1, ×1,1, ×1,22), réduction des animations. Polices intégrées (OFL), 9 illustrations extraites en WebP, 54 icônes du prototype, nœud et fil. Traductions FR/EN (1er lot). Pays, devises, conversion EUR ↔ F CFA. Premiers écrans : splash multilingue, langue et pays, écran de valeur. CI GitHub Actions. `ECRANS.md` (71 écrans du prototype + ajouts), `ACCES.md`, `INSTALL_MAC.md`. 23 tests verts, analyse sans remarque. | Brancher la CI quand le dépôt GitHub existe. Construction Android non essayée en local (sera vérifiée par la CI). |
