# Configuration Vim — Python / C / C++ / Markdown / Makefile

Configuration Vim autonome (**zéro plugin externe**), pensée pour le développement rapide, la norme 42 (C) et la revue de code Git.
La touche `<leader>` est mappée sur **Espace**.

## Installation

1. Placer le fichier de configuration à la racine du dossier personnel :
   `cp .vimrc ~/.vimrc`
2. Lancer Vim (`vim`). Le dossier `~/.vim/undodir` (historique persistant) est créé automatiquement au premier démarrage.
3. *(Optionnel)* Outils CLI recommandés pour tirer parti de toutes les commandes :
   * **Recherche rapide :** `ripgrep` (`rg`) et `universal-ctags` (`ctags`)
   * **Python :** `ruff` (ou `flake8` + `black`)
   * **C / C++ :** `cc`, `c++`, `clang-format`, `c_formatter_42`, `norminette`

---

## Palette syntaxique

| Élément | Couleur | Exemples |
| :--- | :--- | :--- |
| **Mots-clés & contrôle** | Violet (`#c792ea`) | `return`, `raise`, `for`, `if`, `import`, `#include`, `struct` |
| **Fonctions & appels** | Jaune (`#ffd866`) | `def ma_fonc()`, `print()`, `malloc()`, décorateurs |
| **Variables & attributs** | Bleu ciel (`#82d4ff`) | `ma_var`, `obj.attr`, identifiants |
| **Classes & héritage** | Vert (`#5af78e`) | `class Enfant(Parent):`, types C/C++ (`t_list`, `std::vector`) |
| **Chaînes & docstrings** | Orange (`#ffab70`) | `"texte"`, `f"..."`, `"""doc"""`, chemins `#include` |
| **Nombres & constantes** | Rose (`#ff7eb6`) | `42`, `3.14`, `True`, `None`, `MAX_SIZE` |
| **Contexte objet** | Bleu italique (`#6cb6ff`) | `self`, `cls`, `this` |
| **Commentaires** | Gris bleuté italique | `# commentaire`, `/* bloc */` |

---

## Tableau des raccourcis et commandes

### Fichiers, buffers et fenêtres

| Raccourci | Commande | Action |
| :--- | :--- | :--- |
| `Espace + w` | `:w` | Sauvegarder le fichier |
| `Espace + q` | `:q` | Quitter la fenêtre courante |
| `Espace + e` | `:Lexplore` | Ouvrir / fermer l'explorateur latéral |
| `-` | `:Explore` | Ouvrir l'explorateur dans le dossier courant |
| `H` / `L` | `:bprev` / `:bnext` | Buffer précédent / suivant (barre du haut) |
| `]t` / `[t` | `:tabnext` / `:tabprev` | Onglet Vim suivant / précédent |
| `Espace + tn` / `tc` | `:tabnew` / `:tabclose` | Nouvel onglet Vim / fermer l'onglet courant |
| `Espace + 1..9` | `:call GoToBuffer(n)` | Aller directement au buffer n° 1 à 9 |
| `Espace + Espace` | `:buffer #` | Basculer sur le dernier buffer consulté |
| `Espace + x` | `:call CloseBuffer()` | Fermer le buffer actuel sans casser le layout |
| `Espace + X` | `:call CloseOtherBuffers()` | Fermer tous les autres buffers non modifiés |
| `Ctrl + h/j/k/l` | `<C-w>h/j/k/l` | Naviguer entre les fenêtres (splits et terminal) |
| `Ctrl + Flèches` | `:resize` | Redimensionner la fenêtre active |
| `Espace + t` | `:botright terminal` | Ouvrir un terminal en bas (`Echap Echap` pour mode normal) |

### Recherche et navigation

| Raccourci | Commande | Action |
| :--- | :--- | :--- |
| `Espace + f` | `:find <mot>` | Recherche floue de fichier dans le projet |
| `Espace + g` | `:grep <motif>` | Rechercher du texte dans tout le projet |
| `Espace + G` | `:grep <mot_curseur>` | Rechercher le mot sous le curseur dans le projet |
| `Espace + s` | `:%s/mot//gc` | Remplacer le mot sous le curseur (ou sélection) avec confirmation |
| `Espace + h` | `:nohlsearch` | Effacer la surbrillance de recherche |
| `]q` / `[q` | `:cnext` / `:cprev` | Résultat suivant / précédent dans la liste Quickfix |
| `Ctrl + ]` / `Ctrl + t` | `:tag` / `:pop` | Aller à la définition (nécessite `:Ctags`) / revenir |
| — | `:Todo` | Lister tous les `TODO`, `FIXME`, `XXX`, `HACK` du projet |

### Édition et code (Python / C / C++)

| Raccourci | Commande | Action |
| :--- | :--- | :--- |
| `Espace + /` ou `gcc` | `:call ToggleComment()` | Commenter / décommenter la ligne ou la sélection |
| `Espace + i` | `gg=G` | Réindenter tout le fichier sans perdre sa position |
| `Espace + cf` | `:Format` | Formater avec `ruff`/`black`, `c_formatter_42` ou `clang-format` |
| `Espace + cr` | `:Run [args]` | Exécuter le fichier courant (Python, C, C++, Bash) |
| `Espace + cm` | `:Lint` | Vérifier la syntaxe (`flake8`/`ruff`, `make` ou `cc -Wall -Wextra -Werror`) |
| `Espace + cn` | `:Norm` | Lancer `norminette` sur le fichier courant |
| `Espace + cw` | `:Trim` | Supprimer les espaces en fin de ligne |
| `J` / `K` *(Visuel)* | `:m` | Déplacer les lignes sélectionnées vers le bas / le haut |
| `<` / `>` *(Visuel)* | `<gv` / `>gv` | Indenter / désindenter en conservant la sélection |

### Code Review & Git

| Raccourci | Commande | Action |
| :--- | :--- | :--- |
| `Espace + oa` | `:OpenAll [motif]` | Ouvrir tous les fichiers du dépôt Git (ou selon un motif, ex: `**/*.py`) |
| `Espace + oc` | `:OpenChanged` | Ouvrir uniquement les fichiers modifiés ou non suivis par rapport à `HEAD` |
| `Espace + ob` | `:OpenChanged <branche>` | Ouvrir les fichiers modifiés par rapport à une branche (ex: `main`) |
| `Espace + od` | `:DiffBase` | Comparer côte à côte le fichier actuel avec `HEAD` |
| `Espace + oD` | `:DiffBase <ref>` | Comparer le fichier actuel avec un commit ou une branche |
| `Espace + oq` | `:DiffEnd` | Fermer la vue diff et revenir à l'édition normale |
| `Espace + yp` | — | Copier le chemin relatif du fichier courant |
| `Espace + yl` | — | Copier `chemin/fichier:ligne` dans le presse-papiers |

### Bascules d'affichage et diagnostic

| Raccourci | Commande | Action |
| :--- | :--- | :--- |
| `Espace + un` | `:set relativenumber!` | Activer / désactiver les numéros de ligne relatifs |
| `Espace + uw` | `:set wrap!` | Activer / désactiver le retour à la ligne visuel |
| `Espace + us` | `:set spell!` | Activer / désactiver le correcteur orthographique |
| `Espace + ul` | `:set list!` | Afficher / masquer les caractères invisibles (tabulations, espaces) |
| `Espace + ?` | `:SynGroup` | Afficher le groupe de syntaxe sous le curseur |

---

## Personnalisation locale

Pour ajouter des réglages propres à une machine sans modifier le `.vimrc` principal, crée un fichier `~/.vimrc.local` : il est chargé automatiquement à la fin de l'initialisation.
