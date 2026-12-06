# Installation de la config Vim. Tout se passe dans PREFIX (par défaut
# ton dossier personnel), sans sudo. Exemple de test sans toucher à ta
# config : make PREFIX=/tmp/essai
PREFIX  ?= $(HOME)
SCRIPT  := bash ./outils/installer.sh
SOURCES := Makefile README.md LICENSE outils/installer.sh vimrc \
           $(sort $(wildcard vim/*/*.vim vim/*/*/*.vim))

.DEFAULT_GOAL := all
.PHONY: all help install link check uninstall deps sums verify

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

sums: ## régénère MD5SUMS.txt (après une modification)
	@md5sum $(SOURCES) > MD5SUMS.txt
	@echo "MD5SUMS.txt mis à jour"

verify: ## vérifie que les fichiers correspondent à MD5SUMS.txt
	@md5sum --quiet -c MD5SUMS.txt && echo "✔ fichiers intacts"
