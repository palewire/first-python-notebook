#
# Colors
#

# Define ANSI color codes
RESET_COLOR   = \033[m

BLUE       = \033[1;34m
YELLOW     = \033[1;33m
GREEN      = \033[1;32m
RED        = \033[1;31m
BLACK      = \033[1;30m
MAGENTA    = \033[1;35m
CYAN       = \033[1;36m
WHITE      = \033[1;37m

DBLUE      = \033[0;34m
DYELLOW    = \033[0;33m
DGREEN     = \033[0;32m
DRED       = \033[0;31m
DBLACK     = \033[0;30m
DMAGENTA   = \033[0;35m
DCYAN      = \033[0;36m
DWHITE     = \033[0;37m

BG_WHITE   = \033[47m
BG_RED     = \033[41m
BG_GREEN   = \033[42m
BG_YELLOW  = \033[43m
BG_BLUE    = \033[44m
BG_MAGENTA = \033[45m
BG_CYAN    = \033[46m

# Name some of the colors
COM_COLOR   = $(DBLUE)
OBJ_COLOR   = $(DCYAN)
OK_COLOR    = $(DGREEN)
ERROR_COLOR = $(DRED)
WARN_COLOR  = $(DYELLOW)
NO_COLOR    = $(RESET_COLOR)

OK_STRING    = "[OK]"
ERROR_STRING = "[ERROR]"
WARN_STRING  = "[WARNING]"

define banner
    @echo "  $(WHITE)__________$(RESET_COLOR)"
    @echo "$(WHITE) |$(DWHITE) PALEWIRE $(RESET_COLOR)$(WHITE)|$(RESET_COLOR)"
    @echo "$(WHITE) |&&& ======|$(RESET_COLOR)"
    @echo "$(WHITE) |=== ======|$(RESET_COLOR)  $(DWHITE)This is a $(RESET_COLOR)$(DBLACK)$(BG_WHITE)palewire$(RESET_COLOR)$(DWHITE) automation$(RESET_COLOR)"
    @echo "$(WHITE) |=== == %%%|$(RESET_COLOR)"
    @echo "$(WHITE) |[_] ======|$(RESET_COLOR)  $(1)"
    @echo "$(WHITE) |=== ===!##|$(RESET_COLOR)"
    @echo "$(WHITE) |__________|$(RESET_COLOR)"
    @echo ""
endef

#
# Python helpers
#

UV := uv run
PYTHON := $(UV) python -W ignore -m

#
# Commands
#

serve: ## Test the site
	$(call banner,  🧪 Serving test site 🧪)
	@rm -rf docs/_build
	@rm -rf docs/jupyter_execute
	@cd docs && $(UV) make livehtml


build: ## Build a release candidate
	$(call banner,🏗️ Building release candidate 🏗️)
	@cd docs && uv run sphinx-build -b html src _build
	@mkdir -p docs/_build/_extra/
	@rm -rf _dist/
	@mkdir _dist/
	@uv run jupyter lite build --contents ./jupyterlite/ --output-dir=./_dist/
	@mv ./_dist/* docs/_build/_extra/

#
# Extras
#

format: ## Format Python code with Ruff
	$(call banner,       🪥 Cleaning code 🪥)
	@$(UV) ruff format


#
# Checks and worktree helpers (from palewire/python-open-source-template)
#

bootstrap: ## Prepare this checkout and install locked dependencies
	python3 scripts/worktree_bootstrap.py --uv "uv"
	$(MAKE) link-skills

link-skills: ## Link .claude/skills to .github/skills so Claude Code finds the project skills
	@if [ -e .claude/skills ] && [ ! -L .claude/skills ]; then \
		echo ".claude/skills is a real folder, not a link. Move it aside first, then run make link-skills again." >&2; \
		exit 1; \
	fi
	mkdir -p .claude
	ln -sfn ../.github/skills .claude/skills

prune-worktrees: ## List finished worktrees that are safe to remove (ARGS=--apply removes them)
	python3 scripts/worktree_prune.py $(ARGS)

check: diff-check lint format-check type-check workflow-check suppression-check ## Run fast, non-mutating code checks

verify: check build ## Run all local CI checks, including the site build

diff-check: ## Check the diff for whitespace errors
	git diff --check

lint: ## Check code with Ruff
	@$(UV) ruff check

format-check: ## Check formatting with Ruff
	@$(UV) ruff format --check

type-check: ## Check static types with ty
	@$(UV) ty check

workflow-check: ## Audit GitHub Actions workflows with Zizmor
	@$(UV) zizmor .github/workflows

suppression-check: ## Fail if lint or type-check suppressions grew past the baseline
	@$(UV) python scripts/check_suppression_inventory.py

hooks: ## Run all pre-commit hooks (may modify files)
	@$(UV) pre-commit run --all-files

help: ## Show this help. Example: make help
	@egrep -h '\s##\s' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'


# Mark all the commands that don't have a target
.PHONY: help \
        format \
        serve \
        bootstrap link-skills prune-worktrees check verify diff-check lint \
        format-check type-check workflow-check suppression-check hooks
