# Journal des modifications

Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/).

## [1.1.0] - 2026-12-06

### Ajouté
- Barre du haut cliquable : clic gauche sur un buffer pour l'afficher, clic milieu pour le fermer, clic sur un numéro d'onglet pour y aller.
- Copier-coller à la souris : sélection en glissant, `Ctrl+C` copier, `Ctrl+X` couper, `Ctrl+V` coller (aussi `Espace+y` / `Espace+p`), avec le presse-papiers du système (`+clipboard`, sinon wl-copy, xclip, xsel, pbcopy, clip.exe, sinon OSC 52).
- `Ctrl+Q` pour le mode visuel bloc (anciennement `Ctrl+V`).
- Commande `:SynGroup` (`Espace+?`), annoncée mais absente.
- `LICENSE` (MIT), `CHANGELOG.md`, `.gitignore`, `.gitattributes`, `.editorconfig`.
- Cibles `make sums` (régénère `MD5SUMS.txt`) et `make verify` (vérifie les fichiers).

### Corrigé
- `mapleader` était défini après les raccourcis `Espace+cm`, `cf`, `cr`, `cb`, `ct`, `cT` : ils répondaient à `\` au lieu d'Espace.
- Un nom de fichier trop long faisait déborder la barre du haut : il est maintenant coupé.
- Quickfix de `:Lint` : deux erreurs identiques sur deux fichiers différents n'étaient affichées qu'une fois.
- `outils/installer.sh` réécrit (sauvegarde unique, `link`, `check` qui détecte vraiment les erreurs, `uninstall`, `deps`) et protégé contre les fins de ligne Windows.

## [1.0.0]

- Première version : tronc commun, C (norme 42), Python, Go, Makefile ; commandes `:Lint`, `:Format`, `:Run`, `:Build`, `:Test`.
