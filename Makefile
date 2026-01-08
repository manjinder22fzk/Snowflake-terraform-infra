# ============================================================
# Project: Snowflake Near Real-Time Customer 360
# Purpose: Standardized developer & CI commands
# ============================================================

# Use bash for better compatibility (Windows users should use WSL2)
SHELL := /bin/bash

# Default environment (can be overridden: make <command> ENV=dev)
ENV ?= dev

# Validate environment
VALID_ENVS := dev stage prod
ifeq ($(filter $(ENV),$(VALID_ENVS)),)
    $(error Invalid ENV=$(ENV). Must be one of: $(VALID_ENVS))
endif

# Paths
TF_DIR := infra/terraform/envs/$(ENV)
TF_VARS_FILE := $(TF_DIR)/$(ENV).tfvars

# Python
VENV := .venv
PYTHON := $(VENV)/bin/python
PIP := $(VENV)/bin/pip

# Detect OS for path handling
UNAME_S := $(shell uname -s 2>/dev/null || echo "Windows")
ifeq ($(UNAME_S),Windows)
    PYTHON := $(VENV)/Scripts/python.exe
    PIP := $(VENV)/Scripts/pip.exe
endif

# Note: .env variables are automatically loaded in Terraform and dbt commands
# See individual targets for auto-loading logic

# ------------------------------------------------------------
# Help
# ------------------------------------------------------------

.PHONY: help
help:
	@echo ""
	@echo "╔═══════════════════════════════════════════════════════════════╗"
	@echo "║  Snowflake Near Real-Time Customer 360 - Makefile Commands   ║"
	@echo "╚═══════════════════════════════════════════════════════════════╝"
	@echo ""
	@echo "Current environment: ENV=$(ENV)"
	@echo ""
	@echo "📦 Setup & Verification"
	@echo "  make setup                Create venv & install dependencies"
	@echo "  make verify               Verify all tools are installed"
	@echo ""
	@echo "🏗️  Terraform (ENV=dev|stage|prod)"
	@echo "  make tf-init ENV=dev      Initialize Terraform backend"
	@echo "  make tf-validate ENV=dev  Validate Terraform configuration"
	@echo "  make tf-plan ENV=dev      Show Terraform execution plan"
	@echo "  make tf-apply ENV=dev     Apply Terraform changes (DESTRUCTIVE)"
	@echo "  make tf-output ENV=dev    Show Terraform outputs"
	@echo ""
	@echo "🔄 dbt (ENV=dev|stage|prod)"
	@echo "  make dbt-deps             Install dbt package dependencies"
	@echo "  make dbt-debug ENV=dev    Validate dbt connection & config"
	@echo "  make dbt-compile ENV=dev  Compile dbt models to SQL"
	@echo "  make dbt-run ENV=dev      Run dbt models"
	@echo "  make dbt-test ENV=dev     Run dbt tests"
	@echo "  make dbt-seed ENV=dev     Load seed data"
	@echo "  make dbt-docs ENV=dev     Generate dbt documentation"
	@echo ""
	@echo "✅ Quality & Linting"
	@echo "  make lint                 Run SQLFluff linting"
	@echo "  make lint-fix             Run SQLFluff with auto-fix"
	@echo ""
	@echo "🔐 Utilities"
	@echo "  make load-env             Show how to load .env variables in current shell"
	@echo "  make generate-keys        Generate Snowflake key pair for authentication"
	@echo ""
	@echo "🧹 Cleanup"
	@echo "  make clean                Remove build artifacts (preserves venv)"
	@echo "  make clean-all            Remove ALL artifacts including venv"
	@echo ""
	@echo "Examples:"
	@echo "  make tf-init ENV=dev"
	@echo "  make dbt-run ENV=dev"
	@echo "  make dbt-test ENV=stage"
	@echo ""




# ------------------------------------------------------------
# Setup & Verification
# ------------------------------------------------------------

.PHONY: setup
setup:
	@echo "🔧 Setting up local development environment..."
	@echo ""
	@echo "Checking Python installation..."
	@command -v python3 >/dev/null 2>&1 || { echo "❌ Error: python3 not found. Install Python 3.11+ first."; exit 1; }
	@python3 --version | grep -qE "Python 3\.(1[1-9]|[2-9][0-9])" || { echo "⚠️  Warning: Python 3.11+ recommended. Continuing anyway..."; }
	@echo "✅ Python found: $$(python3 --version)"
	@echo ""
	@echo "Creating virtual environment (isolated from system Python)..."
	@if [ ! -d "$(VENV)" ]; then \
		python3 -m venv $(VENV); \
		echo "✅ Virtual environment created at $(VENV)"; \
	else \
		echo "✅ Virtual environment already exists at $(VENV)"; \
	fi
	@echo ""
	@echo "Verifying virtual environment..."
	@test -f $(PYTHON) || { echo "❌ Error: Virtual environment creation failed!"; exit 1; }
	@echo "✅ Using Python from virtual environment: $(PYTHON)"
	@echo ""
	@echo "Upgrading pip (using venv's pip, not system pip)..."
	@$(PYTHON) -m pip install --upgrade pip --quiet
	@echo "✅ pip upgraded"
	@echo ""
	@echo "Installing dependencies into virtual environment..."
	@$(PYTHON) -m pip install -r requirements.txt --quiet
	@echo "✅ All dependencies installed into $(VENV)"
	@echo ""
	@echo "🎉 Setup complete! Your system Python remains untouched."

# ------------------------------------------------------------
# Utilities
# ------------------------------------------------------------

.PHONY: generate-keys
generate-keys:
	@echo "🔐 Generating Snowflake key pair..."
	@chmod +x scripts/generate_snowflake_keypair.sh 2>/dev/null || true
	@bash scripts/generate_snowflake_keypair.sh



# ------------------------------------------------------------
# Environment Variables
# ------------------------------------------------------------

.PHONY: load-env
load-env:
	@if [ ! -f .env ]; then \
		echo "❌ Error: .env file not found!"; \
		echo "   Create .env file first (see setup.md Section 7)"; \
		exit 1; \
	fi
	@echo "📋 To load .env variables into your current shell, run:"
	@echo ""
	@echo "   export \$$(grep -v '^#' .env | xargs)"
	@echo ""
	@echo "💡 Tip: Add this to your ~/.bashrc or ~/.zshrc to auto-load:"
	@echo "   if [ -f .env ]; then export \$$(grep -v '^#' .env | xargs); fi"
	@echo ""
	@echo "✅ Note: Makefile commands automatically load .env for Terraform and dbt commands"


.PHONY: verify
verify:
	@echo "🔍 Verifying development environment..."
	@echo ""
	@echo "Checking tools..."
	@command -v python3 >/dev/null 2>&1 && echo "✅ Python 3: $$(python3 --version)" || echo "❌ Python 3: Not found"
	@command -v terraform >/dev/null 2>&1 && echo "✅ Terraform: $$(terraform version | head -n1)" || echo "❌ Terraform: Not found"
	@command -v make >/dev/null 2>&1 && echo "✅ Make: $$(make --version | head -n1)" || echo "❌ Make: Not found"
	@echo ""
	@echo "Checking virtual environment..."
	@test -d $(VENV) && echo "✅ Virtual environment exists" || echo "❌ Virtual environment not found (run 'make setup')"
	@test -f $(PYTHON) && echo "✅ Python executable found" || echo "❌ Python executable not found"
	@echo ""
	@echo "Checking project structure..."
	@test -d $(TF_DIR) && echo "✅ Terraform directory exists for ENV=$(ENV)" || echo "⚠️  Terraform directory not found for ENV=$(ENV)"
	@test -f $(TF_VARS_FILE) && echo "✅ Terraform vars file exists: $(TF_VARS_FILE)" || echo "⚠️  Terraform vars file not found: $(TF_VARS_FILE)"
	@echo ""
	@echo "Verification complete!"



# ------------------------------------------------------------
# Terraform
# ------------------------------------------------------------

.PHONY: tf-check
tf-check:
	@test -d $(TF_DIR) || { echo "❌ Error: Terraform directory not found: $(TF_DIR)"; exit 1; }
	@test -f $(TF_VARS_FILE) || { echo "⚠️  Warning: tfvars file not found: $(TF_VARS_FILE)"; }
	@command -v terraform >/dev/null 2>&1 || { echo "❌ Error: terraform not found in PATH"; exit 1; }
	@if [ ! -f .env ]; then \
		echo "⚠️  Warning: .env file not found. Terraform may fail without credentials."; \
		echo "   Create .env file (see setup.md Section 7) or set TF_VAR_* variables manually."; \
	fi

.PHONY: tf-init
tf-init: tf-check
	@echo "🚀 Terraform init ($(ENV))"
	@if [ -f .env ]; then \
		echo "📋 Loading environment variables from .env..."; \
		export $$(grep -v '^#' .env | grep -v '^$$' | xargs); \
	fi
	@cd $(TF_DIR) && terraform init

.PHONY: tf-validate
tf-validate: tf-check
	@echo "🔍 Terraform validate ($(ENV))"
	@if [ -f .env ]; then \
		export $$(grep -v '^#' .env | grep -v '^$$' | xargs); \
	fi
	@cd $(TF_DIR) && terraform validate

.PHONY: tf-plan
tf-plan: tf-check
	@echo "📐 Terraform plan ($(ENV))"
	@test -f $(TF_VARS_FILE) || { echo "❌ Error: tfvars file not found: $(TF_VARS_FILE)"; exit 1; }
	@if [ -f .env ]; then \
		export $$(grep -v '^#' .env | grep -v '^$$' | xargs); \
	fi
	@cd $(TF_DIR) && terraform plan -var-file=$(ENV).tfvars

.PHONY: tf-apply
tf-apply: tf-check
	@echo "⚠️  WARNING: This will apply changes to $(ENV) environment!"
	@echo "⚠️  Use Ctrl+C to cancel, or set CONFIRM=true to skip this warning"
	@test "$(CONFIRM)" = "true" || sleep 3
	@echo "🚀 Terraform apply ($(ENV))"
	@test -f $(TF_VARS_FILE) || { echo "❌ Error: tfvars file not found: $(TF_VARS_FILE)"; exit 1; }
	@if [ -f .env ]; then \
		export $$(grep -v '^#' .env | grep -v '^$$' | xargs); \
	fi
	@cd $(TF_DIR) && terraform apply -var-file=$(ENV).tfvars

.PHONY: tf-output
tf-output: tf-check
	@echo "📤 Terraform outputs ($(ENV))"
	@cd $(TF_DIR) && terraform output


# ------------------------------------------------------------
# Quality & Linting
# ------------------------------------------------------------

.PHONY: lint
lint: dbt-check
	@echo "🧹 Running SQLFluff lint"
	@test -f $(PYTHON) && $(PYTHON) -c "import sqlfluff" 2>/dev/null || { echo "❌ Error: sqlfluff not installed. Run 'make setup' first."; exit 1; }
	@cd $(DBT_DIR) && sqlfluff lint models || true

.PHONY: lint-fix
lint-fix: dbt-check
	@echo "🔧 Running SQLFluff with auto-fix"
	@test -f $(PYTHON) && $(PYTHON) -c "import sqlfluff" 2>/dev/null || { echo "❌ Error: sqlfluff not installed. Run 'make setup' first."; exit 1; }
	@cd $(DBT_DIR) && sqlfluff fix models || true


# ------------------------------------------------------------
# Cleanup
# ------------------------------------------------------------

.PHONY: clean
clean:
	@echo "🧽 Cleaning build artifacts (preserving virtual environment)..."
	@test -d $(TF_DIR) && rm -rf $(TF_DIR)/.terraform 2>/dev/null || true
	@echo "✅ Clean complete"

.PHONY: clean-all
clean-all:
	@echo "⚠️  WARNING: This will remove ALL artifacts including virtual environment!"
	@echo "⚠️  Use Ctrl+C to cancel, or set CONFIRM=true to skip this warning"
	@test "$(CONFIRM)" = "true" || sleep 3
	@echo "🧽 Cleaning all artifacts..."
	@rm -rf $(VENV)
	@test -d $(TF_DIR) && rm -rf $(TF_DIR)/.terraform 2>/dev/null || true
	@echo "✅ Deep clean complete. Run 'make setup' to recreate virtual environment."

