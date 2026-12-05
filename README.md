# Configuration Vim — C / Python / Go / Makefile

Configuration Vim autonome : **zéro plugin, zéro installation requise**. Elle ne s'appuie que sur les fichiers de syntaxe et d'indentation livrés avec Vim 9.1.
La touche `<leader>` est **Espace**. `Espace + H` affiche les raccourcis principaux dans une bulle.

## Installation

1. Copier le fichier en `~/.vimrc` (sauvegarde l'ancien avant) :
   ```sh
   cp ~/.vimrc ~/.vimrc.bak 2>/dev/null
   cp vimrc ~/.vimrc
   ```
2. Lancer `vim`. Le dossier `~/.vim/undodir` (historique d'annulation persistant) est créé au premier démarrage.

Le fichier doit garder des fins de ligne Unix (LF). En cas de dizaines d'erreurs au démarrage, c'est probablement des fins de ligne Windows : `sed -i 's/\r$//' ~/.vimrc`.

## Outils facultatifs

Tout fonctionne sans eux ; s'ils sont installés, la config les utilise automatiquement.

| Langage | Outil | Sert à | Sans l'outil |
| :--- | :--- | :--- | :--- |
| Go | `goimports` | formatage + imports à l'enregistrement | `gofmt` (fourni avec Go) |
| Go | `golangci-lint` | `Espace + cm` | `go vet` (fourni avec Go) |
| Python | `ruff` ou `black` | `Espace + cf` | message « aucun formateur » |
| Python | `ruff` ou `flake8` | `Espace + cm` | `python3 -m py_compile` (erreurs de syntaxe) |
| C | `c_formatter_42` ou `clang-format` | `Espace + cf` | message « aucun formateur » |
| C | `norminette` | `:Norm` | message « introuvable » |
| Tous | `ripgrep` (`rg`) | find et grep plus rapides | `glob` et `grep -rnI` |
| Tous | `universal-ctags` | `:Ctags`, `Ctrl + ]` | message « introuvable » |

---

## Palette syntaxique

Même signification dans les trois langages.

| Élément | Couleur | Exemples |
| :--- | :--- | :--- |
| Mots-clés, contrôle | Violet `#c792ea` | `if`, `return`, `func`, `def`, `package`, `#include` |
| Fonctions et appels | Jaune `#ffd866` | `func Jouer()`, `fmt.Sprintf()`, `def f()`, `printf()` |
| Variables, attributs, champs | Bleu ciel `#82d4ff` | `x := 1`, `obj.attr`, `p.Champ` |
| Types, classes, structs | Vert `#5af78e` | `uint8`, `type Carte struct`, `t_list`, `class A(B)` |
| Chaînes, docstrings | Orange `#ffab70` | `"texte"`, `` `brut` ``, `"""doc"""`, `<stdio.h>` |
| Nombres, constantes | Rose `#ff7eb6` | `42`, `true`, `nil`, `None`, `NULL`, `iota`, `MAX_SIZE` |
| Spécial | Cyan `#56e0e0` | `%d`, `%v`, `%w`, `\n`, `len`, `print`, `//go:embed` |
| Paramètres et contexte objet | Bleu italique `#6cb6ff` | `self`, `cls`, récepteur et paramètres, **dans la signature et dans tout le corps de la fonction** |
| Commentaires | Gris bleuté italique | `// …`, `# …`, `/* … */` ; en Go, `[Lien]` et `` `code` `` ressortent légèrement |

---

## Raccourcis

### Buffers

| Raccourci | Action |
| :--- | :--- |
| `H` / `L` (ou `[b` / `]b`) | Buffer précédent / suivant |
| `Espace + 1..9` | Aller au buffer n° 1 à 9 |
| `Espace + Espace` | Dernier buffer consulté |
| `Espace + b` / `Espace + B` | Choisir un buffer par son nom / dans la liste |
| `Espace + x` | Fermer le buffer sans casser la disposition des fenêtres |
| `Espace + X` | Fermer tous les autres buffers non modifiés |

La barre du haut montre les buffers à gauche (`+` si modifié) et, s'il y en a plusieurs, les onglets à droite.

### Onglets

| Raccourci | Action |
| :--- | :--- |
| `Espace + tn` | Nouvel onglet |
| `Espace + to` | Ouvrir le buffer courant dans un nouvel onglet |
| `Espace + tc` | Fermer l'onglet |
| `Espace + tO` | Fermer tous les autres onglets |
| `Espace + th` / `Espace + tl` (ou `[t` / `]t`) | Onglet précédent / suivant |
| `Espace + t1..9` | Aller à l'onglet n° 1 à 9 |
| `Espace + tH` / `Espace + tL` | Déplacer l'onglet à gauche / à droite |

### Fenêtres

| Raccourci | Action |
| :--- | :--- |
| `Ctrl + h/j/k/l` | Aller à la fenêtre voisine (aussi depuis le terminal et l'explorateur) |
| `Espace + -` / `Espace + \|` | Split horizontal / vertical |
| `Ctrl + Flèches` | Redimensionner |
| `Espace + =` | Égaliser les fenêtres |
| `Espace + z` | Zoom : agrandir la fenêtre courante, puis restaurer |
| `Espace + q` | Fermer la fenêtre |

### Terminal

| Raccourci | Action |
| :--- | :--- |
| `Espace + T` | **Ouvrir / fermer le même terminal** en bas (il garde son historique) |
| `Espace + tv` | Nouveau terminal en split vertical |
| `Espace + tt` | Nouveau terminal dans un onglet |
| `Échap Échap` | Passer en mode normal dans le terminal (puis `Espace + T` pour le cacher) |

Le terminal s'ouvre dans le dossier du fichier courant, n'apparaît pas dans la barre des buffers et se ferme quand le shell se termine (`exit`).

### Find et grep

| Raccourci | Action |
| :--- | :--- |
| `Espace + ff` | Trouver un fichier dans le projet et l'ouvrir |
| `Espace + fs` / `Espace + fv` / `Espace + ft` | … dans un split / un split vertical / un onglet |
| `Espace + fr` | Fichiers récents |
| `Espace + g` | Chercher un motif dans le projet |
| `Espace + g` *(visuel)* | Chercher le texte sélectionné (littéral) |
| `Espace + G` | Chercher le mot sous le curseur (mot entier) |
| `]q` / `[q` | Résultat suivant / précédent |
| `Espace + co` / `Espace + cc` | Ouvrir / fermer la liste des résultats (quickfix) |
| `Espace + s` | Remplacer le mot sous le curseur (ou la sélection) dans le fichier, avec confirmation |
| `Espace + h` | Effacer la surbrillance de recherche |
| `:Todo` | Lister les `TODO`, `FIXME`, `XXX`, `HACK` du projet |
| `Espace + e` / `-` | Explorateur latéral / explorateur dans la fenêtre |

La recherche de fichiers est floue quand Vim le permet (`findfunc`, Vim 9.1.0831 et plus) ; sinon c'est la complétion classique de `:find`. Sont ignorés : `.git`, `node_modules`, `venv`, `__pycache__`, `bin/`, `*.o`, `*.pyc`.

### Édition et code

| Raccourci | Action |
| :--- | :--- |
| `Espace + /` ou `gcc` / `gc` *(visuel)* | Commenter / décommenter |
| `Espace + cf` | Formater le fichier |
| `Espace + cr` | Lancer : `go run` du package, `python3`, compilation C puis exécution, `make` |
| `Espace + cm` | Linter, résultats dans la quickfix |
| `Espace + cw` | Supprimer les espaces en fin de ligne |
| `Espace + i` | Réindenter tout le fichier |
| `J` / `K` *(visuel)* | Déplacer les lignes sélectionnées |
| `:Norm` (`Espace + cn`) | norminette sur le fichier |

### Go

| Raccourci | Action |
| :--- | :--- |
| *(automatique)* | `goimports` / `gofmt` à chaque enregistrement ; erreur de syntaxe → fichier inchangé, erreur affichée ; un seul `u` annule |
| `Espace + uf` | Activer / couper le formatage à l'enregistrement |
| `K` | `go doc` du mot sous le curseur dans une bulle (`Couleur`, `fmt.Sprintf`) |
| `Espace + cb` | `go build ./...` (depuis la racine du module) |
| `Espace + cm` | `golangci-lint run ./...` (sinon `go vet`) |
| `Espace + ct` / `Espace + cT` | Tests de tout le module / du package courant, dans un terminal |
| `iferr` + Espace | *(insertion)* `if err != nil { return err }` |

Fichiers `.go` : tabulations, repère à 80 colonnes, commentaires qui reviennent à la ligne seuls à 80 colonnes, `//` ajouté avec Entrée dans un commentaire.

### Revue de code Git

| Raccourci | Action |
| :--- | :--- |
| `Espace + oc` | Ouvrir les fichiers modifiés ou non suivis (par rapport à `HEAD`) |
| `Espace + ob` | Ouvrir les fichiers modifiés par rapport à une branche |
| `Espace + oa` | Ouvrir tous les fichiers du dépôt |
| `Espace + od` / `Espace + oD` | Diff côte à côte avec `HEAD` / avec une référence |
| `Espace + oq` | Quitter la vue diff |
| `Espace + yp` / `Espace + yl` | Copier `chemin` / `chemin:ligne` |

La barre d'état affiche la **branche Git** du fichier.

### Bascules et diagnostic

| Raccourci | Action |
| :--- | :--- |
| `Espace + un` | Numéros relatifs |
| `Espace + uw` | Retour à la ligne visuel |
| `Espace + us` | Correcteur orthographique |
| `Espace + ul` | Caractères invisibles |
| `Espace + uf` | Formatage Go à l'enregistrement |
| `Espace + ?` | Groupe de syntaxe sous le curseur (`:SynGroup`) |
| `Espace + H` | Bulle d'aide (`:Aide`) |

---

## Personnalisation locale

Les réglages propres à une machine vont dans `~/.vimrc.local`, chargé automatiquement à la fin.
