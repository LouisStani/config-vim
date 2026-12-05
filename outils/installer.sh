#!/usr/bin/env bash
# ==============================================================
#  outils/installer.sh : installation de la config Vim, appelé par le
#  Makefile. Tout se passe dans PREFIX (par défaut $HOME), sans sudo.
#
#    installer.sh install   PREFIX   copie les fichiers
#    installer.sh link      PREFIX   liens symboliques vers le dépôt
#    installer.sh check     PREFIX   Vim démarre-t-il sans erreur ?
#    installer.sh uninstall PREFIX   retire et restaure la sauvegarde
#    installer.sh deps               outils présents / absents
# ==============================================================
set -euo pipefail

DEPOT="$(cd "$(dirname "$0")/.." && pwd)"
ACTION="${1:-}"
PREFIX="${2:-$HOME}"
SAUVEGARDES="$PREFIX/.vim-config-backup"
INDEX="$SAUVEGARDES/index"          # cible <TAB> sauvegarde (ou ABSENT)

vert()  { printf '\033[32m%s\033[0m\n' "$*"; }
jaune() { printf '\033[33m%s\033[0m\n' "$*"; }
rouge() { printf '\033[31m%s\033[0m\n' "$*" >&2; }

# Couples « source relative au dépôt » -> « cible relative à PREFIX »
fichiers() {
    printf '%s\t%s\n' "vimrc" ".vimrc"
    (cd "$DEPOT" && find vim -type f | LC_ALL=C sort) | while read -r f; do
        printf '%s\t%s\n' "$f" ".${f}"
    done
}

# La cible a-t-elle déjà été sauvegardée (ou notée absente) ?
deja_indexe() {
    [ -f "$INDEX" ] && cut -f1 "$INDEX" | grep -qxF "$1"
}

# --------------------------------------------------------------
# install / link
# --------------------------------------------------------------
installer() {
    local mode="$1" date_sauvegarde dossier_sauvegarde
    date_sauvegarde="$(date +%Y%m%d-%H%M%S)"
    dossier_sauvegarde="$SAUVEGARDES/$date_sauvegarde"
    local installes=0 a_jour=0 sauvegardes=0

    while IFS=$'\t' read -r src cible; do
        local s="$DEPOT/$src" c="$PREFIX/$cible"
        # déjà à jour : rien à faire, et surtout pas de sauvegarde inutile
        if [ "$mode" = link ] && [ -L "$c" ] && [ "$(readlink "$c")" = "$s" ]; then
            a_jour=$((a_jour + 1)); continue
        fi
        if [ "$mode" = copy ] && [ -f "$c" ] && [ ! -L "$c" ] && cmp -s "$s" "$c"; then
            a_jour=$((a_jour + 1)); continue
        fi
        # première fois qu'on touche cette cible : sauvegarde (une seule fois)
        if ! deja_indexe "$cible"; then
            mkdir -p "$SAUVEGARDES"
            if [ -e "$c" ] || [ -L "$c" ]; then
                mkdir -p "$(dirname "$dossier_sauvegarde/$cible")"
                cp -P "$c" "$dossier_sauvegarde/$cible"
                printf '%s\t%s\n' "$cible" "$dossier_sauvegarde/$cible" >> "$INDEX"
                sauvegardes=$((sauvegardes + 1))
            else
                printf '%s\tABSENT\n' "$cible" >> "$INDEX"
            fi
        fi
        mkdir -p "$(dirname "$c")"
        rm -f "$c"
        if [ "$mode" = link ]; then ln -s "$s" "$c"; else cp "$s" "$c"; fi
        echo "  installé : ~/${cible}"
        installes=$((installes + 1))
    done < <(fichiers)

    mkdir -p "$PREFIX/.vim/undodir"
    echo
    vert "✔ ${installes} fichier(s) installé(s) ($( [ "$mode" = link ] && echo liens || echo copies )), ${a_jour} déjà à jour."
    if [ "$sauvegardes" -gt 0 ]; then
        echo "  Ancienne config sauvegardée dans : $dossier_sauvegarde"
    fi
    echo "  Pour annuler : make uninstall"
    echo "  Rien à relancer : le prochain « vim » utilise la nouvelle config."
    echo "  Dans un Vim déjà ouvert : :source ~/.vimrc"
}

# --------------------------------------------------------------
# uninstall
# --------------------------------------------------------------
desinstaller() {
    if [ ! -f "$INDEX" ]; then
        jaune "Rien à désinstaller (aucune installation trouvée dans $PREFIX)."
        return 0
    fi
    local restaures=0 retires=0
    while IFS=$'\t' read -r cible sauvegarde; do
        local c="$PREFIX/$cible"
        rm -f "$c"
        if [ "$sauvegarde" = ABSENT ]; then
            retires=$((retires + 1))
            # supprime les dossiers devenus vides (jamais ~/.vim lui-même)
            local d
            d="$(dirname "$c")"
            while [ "$d" != "$PREFIX" ] && [ "$d" != "$PREFIX/.vim" ] \
                  && rmdir "$d" 2>/dev/null; do
                d="$(dirname "$d")"
            done
        else
            mkdir -p "$(dirname "$c")"
            cp -P "$sauvegarde" "$c"
            restaures=$((restaures + 1))
        fi
    done < "$INDEX"
    rm -f "$INDEX"
    vert "✔ ${retires} fichier(s) retiré(s), ${restaures} restauré(s) depuis la sauvegarde."
    echo "  Les sauvegardes restent dans $SAUVEGARDES (supprime-les à la main si tu veux)."
}

# --------------------------------------------------------------
# check : Vim démarre sans erreur avec un fichier de chaque langage
# --------------------------------------------------------------
verifier() {
    if [ ! -f "$PREFIX/.vimrc" ]; then
        rouge "✘ Pas de $PREFIX/.vimrc : lance d'abord « make install »."
        return 1
    fi
    local tmp
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' RETURN
    printf 'package main\n\nimport "fmt"\n\n// main affiche.\nfunc main() { fmt.Println("ok") }\n' > "$tmp/essai.go"
    printf '#include <stdio.h>\n\nint\tmain(int argc, char **argv)\n{\n\t(void)argv;\n\treturn (argc);\n}\n' > "$tmp/essai.c"
    printf 'def f(x: int) -> int:\n    return x + 1\n' > "$tmp/essai.py"
    printf 'all:\n\t@echo ok\n' > "$tmp/Makefile"

    # Pas de « vim -es » ni « -u fichier » : ils démarrent en mode compatible
    # et donnent de fausses erreurs. --cmd redir capture aussi les erreurs
    # du vimrc lui-même.
    ( cd "$tmp" && HOME="$PREFIX" TERM=xterm-256color timeout 30 \
        vim -N -i NONE --not-a-term \
            --cmd "redir! > $tmp/messages" \
            essai.go -c 'e essai.c' -c 'e essai.py' -c 'e Makefile' \
            -c 'redir END' -c 'qa!' < /dev/null > /dev/null 2>&1 ) || true

    if [ ! -s "$tmp/messages" ] && [ ! -f "$tmp/messages" ]; then
        rouge "✘ Vim n'a pas pu démarrer."
        return 1
    fi
    if grep -qE 'E[0-9]+:' "$tmp/messages"; then
        rouge "✘ Vim affiche des erreurs au démarrage :"
        grep -vE '^\s*$' "$tmp/messages" >&2
        return 1
    fi
    vert "✔ Vim démarre sans erreur (Go, C, Python, Makefile)."
}

# --------------------------------------------------------------
# deps : ce qui est présent sur ce poste, sans rien installer
# --------------------------------------------------------------
dependances() {
    local ligne nom role version
    while IFS='|' read -r nom role; do
        [ -z "$nom" ] && continue
        version=""
        case "$nom" in
            pytest)
                if version="$(python3 -c 'import pytest; print(pytest.__version__)' 2>/dev/null)"; then
                    printf '  \033[32m✔\033[0m %-15s %s\n' "$nom" "$version"
                else
                    printf '  \033[31m✘\033[0m %-15s %s\n' "$nom" "$role"
                fi
                continue ;;
        esac
        if command -v "$nom" > /dev/null 2>&1; then
            case "$nom" in
                go)     version="$(go version 2>/dev/null)" ;;
                gofmt)  version="(fourni avec Go)" ;;
                *)      version="$(timeout 5 "$nom" --version 2>&1 | head -1)" || true ;;
            esac
            printf '  \033[32m✔\033[0m %-15s %s\n' "$nom" "${version:0:60}"
        else
            printf '  \033[31m✘\033[0m %-15s %s\n' "$nom" "$role"
        fi
    done <<'LISTE'
vim|obligatoire
git|barre d'état (branche) et revue Git
make|installation de cette config, :Build et :Test en C
cc|:Lint, :Build et :Run en C
python3|:Run, :Build et :Test en Python
norminette|:Lint en C (norme 42)
flake8|:Lint en Python
mypy|:Lint en Python
pytest|:Test en Python (sinon unittest)
go|tout le Go
gofmt|formatage Go (fourni avec Go)
goimports|formatage Go + imports (facultatif, sinon gofmt)
golangci-lint|:Lint en Go (facultatif, sinon staticcheck)
staticcheck|:Lint en Go (facultatif)
c_formatter_42|:Format en C (facultatif)
rg|find et grep plus rapides (facultatif, sinon grep)
ctags|:Ctags (facultatif)
LISTE
}

case "$ACTION" in
    install)   installer copy ;;
    link)      installer link ;;
    uninstall) desinstaller ;;
    check)     verifier ;;
    deps)      dependances ;;
    *)         rouge "usage : $0 {install|link|uninstall|check|deps} [PREFIX]"; exit 2 ;;
esac
