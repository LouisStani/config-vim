# Installation de la config Vim. Tout se passe dans PREFIX (par défaut
# ton dossier personnel), sans sudo. Exemple de test sans toucher à ta
# config : make PREFIX=/tmp/essai
PREFIX  ?= $(HOME)
SCRIPT  := bash ./outils/installer.sh

.DEFAULT_GOAL := all
.PHONY: all help install link check uninstall deps

all: install check ## installe (copie) puis vérifie que Vim démarre sans erreur

help: ## liste les cibles
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "}; {printf "  %-10s %s\n", $$1, $$2}'

install: ## sauvegarde l'ancienne config puis copie les fichiers dans ~/.vimrc et ~/.vim
	@$(SCRIPT) install "$(PREFIX)"

link: ## comme install, mais avec des liens vers le dépôt (un git pull suffit pour mettre à jour)
	@$(SCRIPT) link "$(PREFIX)"
	@$(SCRIPT) check "$(PREFIX)"

check: ## vérifie que Vim démarre sans erreur avec un fichier Go, C, Python et un Makefile
	@$(SCRIPT) check "$(PREFIX)"

uninstall: ## retire les fichiers installés et restaure la config d'avant
	@$(SCRIPT) uninstall "$(PREFIX)"

deps: ## affiche les outils présents (✔) ou absents (✘), sans rien installer
	@$(SCRIPT) deps
