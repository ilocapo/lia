# Lia commands. On the Mac, run them with `./lia <command>` (or `make <command>`
# if make is installed): they are forwarded to the tools container.

ifeq ($(wildcard /.dockerenv),)
# ---------- on the host: forward everything to the container ----------
.DEFAULT_GOAL := help
%:
	@./lia $@
help:
	@./lia help
else
# ---------- inside the tools container ----------
.DEFAULT_GOAL := help
SHELL := /bin/bash
MOBILE := apps/mobile
ADMIN := apps/admin
CORE := packages/lia_core
PACKAGES := $(CORE) $(MOBILE) $(ADMIN)
WEB_PORT ?= 8080
ADMIN_PORT ?= 8081
GIT_NAME ?= Ilona Capo
GIT_EMAIL ?= ilona.capo@epitech.eu

.PHONY: github-login github-remote push help setup deps gen dev app preview admin web db-start db-stop db-status db-reset db-seed test test-flutter test-db test-functions lint format build-web build-android clean

help: ## List the commands
	@echo "Commandes Lia (à lancer avec ./lia <commande>) :"
	@grep -hE '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN{FS=":.*## "}{printf "  %-16s %s\n",$$1,$$2}'

setup: ## First install: git, .env, packages, generated code
	@[ -d .git ] || git init -b main
	@git config user.name >/dev/null || git config user.name "$(GIT_NAME)"
	@git config user.email >/dev/null || git config user.email "$(GIT_EMAIL)"
	@[ -f .env ] || (cp .env.example .env && echo "Fichier .env créé depuis .env.example")
	@$(MAKE) --no-print-directory deps gen
	@echo "Installation terminée. Lancez maintenant : ./lia dev"

deps: ## Install Dart and Flutter packages
	flutter pub get

gen: ## Generate code (translations)
	cd $(CORE) && flutter gen-l10n

dev: db-start app ## Local Supabase + the app in the browser (hot reload with r)

app: ## The mobile app in the browser, without Supabase
	@echo ""
	@echo "  Sur ce Mac :    http://localhost:$(WEB_PORT)"
	@[ -z "$(LIA_LAN_IP)" ] || echo "  Sur l'iPhone :  http://$(LIA_LAN_IP):$(WEB_PORT)  (même Wi-Fi)"
	@echo "  Tapez r pour recharger, q pour quitter."
	@echo ""
	cd $(MOBILE) && flutter run -d web-server --web-hostname 0.0.0.0 --web-port $(WEB_PORT) --dart-define-from-file=../../.env

preview: ## Fast optimised version of the app, best to try on the iPhone (no hot reload)
	cd $(MOBILE) && flutter build web --release --dart-define-from-file=../../.env
	@echo ""
	@echo "  Sur ce Mac :    http://localhost:$(WEB_PORT)"
	@[ -z "$(LIA_LAN_IP)" ] || echo "  Sur l'iPhone :  http://$(LIA_LAN_IP):$(WEB_PORT)  (même Wi-Fi)"
	@echo "  Ctrl+C pour arrêter."
	@echo ""
	node tools/serve.mjs $(MOBILE)/build/web $(WEB_PORT)

admin: ## The Lia team back-office in the browser
	@echo "  Back-office : http://localhost:$(ADMIN_PORT)"
	cd $(ADMIN) && flutter run -d web-server --web-hostname 0.0.0.0 --web-port $(ADMIN_PORT) --dart-define-from-file=../../.env

web: ## Public web pages (legal, /don, sharing) — arrives in phase 10
	@echo "Les pages web publiques arrivent en phase 10."

db-start: ## Start local Supabase (database, auth, storage, studio)
	supabase start
	@echo "Studio (base de données) : http://localhost:54323"

db-stop: ## Stop local Supabase
	supabase stop

db-status: ## Show local Supabase URLs and keys
	supabase status

db-reset: ## Recreate the local database from migrations and seed data
	supabase db reset

db-seed: db-reset ## Reload demo data (same as db-reset)

test: test-flutter test-db test-functions ## All tests

test-flutter: ## Flutter tests (core, mobile, admin)
	@set -e; for p in $(PACKAGES); do echo "== $$p"; (cd $$p && flutter test); done

test-db: ## Row-level security tests (pgTAP)
	@if ls supabase/tests/*.sql >/dev/null 2>&1; then supabase test db; else echo "Pas encore de tests de base (phase 2)."; fi

test-functions: ## Edge Functions tests (Deno)
	@if ls supabase/functions/*/*_test.ts >/dev/null 2>&1; then cd supabase/functions && deno test --allow-all; else echo "Pas encore d'Edge Functions."; fi

lint: ## Formatting check and static analysis
	dart format --output=none --set-exit-if-changed $(PACKAGES)
	flutter analyze --fatal-infos $(PACKAGES)

format: ## Format all Dart code
	dart format $(PACKAGES)

build-web: ## Release web builds of the app and the back-office
	cd $(MOBILE) && flutter build web --release
	cd $(ADMIN) && flutter build web --release

build-android: ## Android release build (run through ./lia build-android)
	@command -v sdkmanager >/dev/null || { echo "Lancez ./lia build-android depuis le Mac."; exit 1; }
	cd $(MOBILE) && flutter build appbundle --release --dart-define-from-file=../../.env

GITHUB_REPO ?= git@github.com:ilocapo/lia.git

github-login: ## Optional: sign in the GitHub CLI (CI status, pull requests)
	gh auth login --hostname github.com --git-protocol ssh --skip-ssh-key --web

github-remote:
	@git config --unset credential.https://github.com.helper 2>/dev/null || true
	@git config core.sshCommand "ssh -i /root/.ssh/lia_github -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/root/.config/gh/known_hosts"
	@git remote get-url origin >/dev/null 2>&1 && git remote set-url origin $(GITHUB_REPO) || git remote add origin $(GITHUB_REPO)
	@echo "Dépôt relié : $(GITHUB_REPO)"

push: github-remote ## Send the commits to GitHub
	git push -u origin HEAD

clean: ## Remove build outputs
	@for p in $(PACKAGES); do (cd $$p && flutter clean); done
endif
