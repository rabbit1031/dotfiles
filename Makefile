DOTFILES_DIR := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))
PLATFORM     := $(shell uname -s)
FORCE        ?=
LN_FLAGS     := -sv$(if $(FORCE),f)
PNPM_CONFIG_DIR := $(if $(filter Darwin,$(PLATFORM)),$(HOME)/Library/Preferences/pnpm,$(or $(XDG_CONFIG_HOME),$(HOME)/.config)/pnpm)

.PHONY: all link link-force link-bash link-zsh link-nvim link-starship link-git link-gemini link-claude link-codex link-npm link-pnpm link-ghostty link-zed link-mise link-colima help

all: link-bash link-zsh link-nvim link-starship link-git link-gemini link-claude link-codex link-npm link-pnpm link-ghostty link-zed link-mise link-colima

link: all

link-force:
	$(MAKE) all FORCE=1

# Safely link a directory: remove existing symlink, backup real dir, then link.
# Usage: $(call SAFE_LINK_DIR,src,dest)
define SAFE_LINK_DIR
@if [ -L "$(2)" ]; then \
	rm -f "$(2)"; \
elif [ -d "$(2)" ]; then \
	echo "Warning: $(2) is an existing standard directory. Backing it up to $(2).bak"; \
	mv "$(2)" "$(2).bak"; \
elif [ -e "$(2)" ]; then \
	rm -f "$(2)"; \
fi
@ln -svn "$(1)" "$(2)"
endef

link-bash:
	ln $(LN_FLAGS) $(DOTFILES_DIR)/bash/.bash_profile $(HOME)/.bash_profile
	ln $(LN_FLAGS) $(DOTFILES_DIR)/bash/.bashrc $(HOME)/.bashrc

link-zsh:
	ln $(LN_FLAGS) $(DOTFILES_DIR)/zsh/.zshrc $(HOME)/.zshrc
	@if [ -r "$(DOTFILES_DIR)/zsh/.zshrc.$(PLATFORM)" ]; then \
		ln $(LN_FLAGS) "$(DOTFILES_DIR)/zsh/.zshrc.$(PLATFORM)" "$(HOME)/.zshrc.$(PLATFORM)"; \
	fi

link-nvim:
	@mkdir -pv $(HOME)/.config
	$(call SAFE_LINK_DIR,$(DOTFILES_DIR)/nvim,$(HOME)/.config/nvim)

link-starship:
	@mkdir -pv $(HOME)/.config
	ln $(LN_FLAGS) $(DOTFILES_DIR)/starship.toml $(HOME)/.config/starship.toml

link-git:
	ln $(LN_FLAGS) $(DOTFILES_DIR)/git/.gitconfig $(HOME)/.gitconfig
	ln $(LN_FLAGS) $(DOTFILES_DIR)/git/.gitignore_global $(HOME)/.gitignore_global

link-gemini:
	@mkdir -pv $(HOME)/.gemini
	ln $(LN_FLAGS) $(DOTFILES_DIR)/agents/gemini/settings.json $(HOME)/.gemini/settings.json
	ln $(LN_FLAGS) $(DOTFILES_DIR)/agents/AGENTS.md $(HOME)/.gemini/GEMINI.md
	$(call SAFE_LINK_DIR,$(DOTFILES_DIR)/agents/gemini/policies,$(HOME)/.gemini/policies)

link-claude:
	@mkdir -pv $(HOME)/.claude
	ln $(LN_FLAGS) $(DOTFILES_DIR)/agents/AGENTS.md $(HOME)/.claude/CLAUDE.md
	ln $(LN_FLAGS) $(DOTFILES_DIR)/agents/claude/settings.json $(HOME)/.claude/settings.json
	@mkdir -pv $(HOME)/.claude-openrouter
	ln $(LN_FLAGS) $(DOTFILES_DIR)/agents/AGENTS.md $(HOME)/.claude-openrouter/CLAUDE.md
	ln $(LN_FLAGS) $(DOTFILES_DIR)/agents/claude/settings.openrouter.json $(HOME)/.claude-openrouter/settings.openrouter.json
	ln $(LN_FLAGS) $(DOTFILES_DIR)/agents/claude/ccstatusline-settings.openrouter.json $(HOME)/.claude-openrouter/ccstatusline-settings.json
	$(call SAFE_LINK_DIR,$(DOTFILES_DIR)/agents/claude/statusline,$(HOME)/.claude-openrouter/statusline)
	$(call SAFE_LINK_DIR,$(DOTFILES_DIR)/agents/claude/plugins/notion-workflow/skills,$(HOME)/.claude-openrouter/skills)
	@mkdir -pv $(HOME)/.config/ccstatusline
	ln $(LN_FLAGS) $(DOTFILES_DIR)/agents/claude/ccstatusline-settings.json $(HOME)/.config/ccstatusline/settings.json
	@# ~/.claude/skills は実ディレクトリにして、スキルごとにリンク
	@if [ -L "$(HOME)/.claude/skills" ]; then rm -f "$(HOME)/.claude/skills"; fi
	@mkdir -pv $(HOME)/.claude/skills
	@for d in $(DOTFILES_DIR)/agents/claude/plugins/notion-workflow/skills/* $(DOTFILES_DIR)/agents/claude/skills/*; do \
		ln -sfvn "$$d" "$(HOME)/.claude/skills/$${d##*/}"; \
	done

link-codex:
	@mkdir -pv $(HOME)/.codex
	ln $(LN_FLAGS) $(DOTFILES_DIR)/agents/codex/config.toml $(HOME)/.codex/config.toml
	@test -e $(HOME)/.codex/local.config.toml || { touch $(HOME)/.codex/local.config.toml; echo "created $(HOME)/.codex/local.config.toml"; }

link-npm:
	ln $(LN_FLAGS) $(DOTFILES_DIR)/.npmrc $(HOME)/.npmrc

link-pnpm:
	@mkdir -pv $(PNPM_CONFIG_DIR)
	ln $(LN_FLAGS) $(DOTFILES_DIR)/pnpm/config.yaml $(PNPM_CONFIG_DIR)/config.yaml

link-ghostty:
	@mkdir -pv $(HOME)/.config/ghostty
	ln $(LN_FLAGS) $(DOTFILES_DIR)/config.ghostty $(HOME)/.config/ghostty/config.ghostty

link-zed:
	@mkdir -pv $(HOME)/.config/zed
	ln $(LN_FLAGS) $(DOTFILES_DIR)/zed/settings.json $(HOME)/.config/zed/settings.json

link-mise:
	@mkdir -pv $(HOME)/.config/mise
	ln $(LN_FLAGS) $(DOTFILES_DIR)/mise/config.toml $(HOME)/.config/mise/config.toml

link-colima:
	@mkdir -pv $(HOME)/.colima/default
	ln $(LN_FLAGS) $(DOTFILES_DIR)/colima/colima.yaml $(HOME)/.colima/default/colima.yaml

help:
	@echo "Usage: make [target]"
	@echo ""
	@echo "Targets:"
	@echo "  link          Link all dotfiles (safe)"
	@echo "  link-force    Link all dotfiles (force overwrite)"
	@echo "  link-bash     Link bash config"
	@echo "  link-zsh      Link zsh config"
	@echo "  link-nvim     Link Neovim config"
	@echo "  link-starship Link Starship config"
	@echo "  link-git      Link Git config"
	@echo "  link-gemini   Link Gemini agent config"
	@echo "  link-claude   Link Claude agent config"
	@echo "  link-codex    Link Codex agent config"
	@echo "  link-npm      Link npm config"
	@echo "  link-pnpm     Link pnpm config"
	@echo "  link-ghostty  Link Ghostty config"
	@echo "  link-zed      Link Zed config"
	@echo "  link-mise     Link mise config"
	@echo "  link-colima   Link colima config"
