#
# Filename: modules/wtree/Makefile
# Last edited: 2026-12-02 18:45:58
# Description: Register the local worktree proxy module.
#

# Freeze external values before the core-file checks invoke $(shell). GNU Make
# exports command-line variables to each shell, evaluating recursive values.
# Project-defined variables remain expandable.
ifneq ($(filter command line environment environment override,$(origin WTREE_PORT)),)
override WTREE_PORT := $(value WTREE_PORT)
endif
ifneq ($(filter command line environment environment override,$(origin WTREE_SLUG)),)
override WTREE_SLUG := $(value WTREE_SLUG)
endif
ifneq ($(filter command line environment environment override,$(origin WTREE_VERSION)),)
override WTREE_VERSION := $(value WTREE_VERSION)
endif
ifneq ($(filter command line environment environment override,$(origin WTREE_BIN)),)
override WTREE_BIN := $(value WTREE_BIN)
endif
ifneq ($(filter command line environment environment override,$(origin WTREE_RELEASE_URL)),)
override WTREE_RELEASE_URL := $(value WTREE_RELEASE_URL)
endif
ifneq ($(filter command line environment environment override,$(origin WTREE_CERT_FILE)),)
override WTREE_CERT_FILE := $(value WTREE_CERT_FILE)
endif
ifneq ($(filter command line environment environment override,$(origin WTREE_KEY_FILE)),)
override WTREE_KEY_FILE := $(value WTREE_KEY_FILE)
endif

MF_WTREE_CORE_FILES := .makefiles/modules/Makefile $(addprefix .makefiles/modules/core/,clean.mk discover-common.sh dispatch.mk help.mk paths.mk registry.mk remove-with-guardrails.sh)
MF_WTREE_MISSING_CORE := $(foreach file,$(MF_WTREE_CORE_FILES),$(if $(shell test -s $(file) && test -f $(file) && test ! -L $(file) && printf yes),,$(file)))
ifneq ($(strip $(MF_WTREE_MISSING_CORE)),)
$(error wtree: Makefiles core is missing or invalid: $(MF_WTREE_MISSING_CORE))
endif

-include .makefiles/modules/Makefile

# The shared dispatch gate uses /bin/true, which is absent on macOS.
ifneq ($(MF_LEGACY_GOALS),1)
ifneq ($(filter-out 0 1,$(words $(MAKECMDGOALS))),)
ifneq ($(wildcard .makefiles/modules/$(MF_DISPATCH_MODULE)/Makefile),)
ifeq ($(MF_DISPATCH_MODULE),wtree)
# The dispatcher runs a recursive make. Do not serialize command-line values
# back into MAKEFLAGS: GNU Make would re-evaluate literal $(...) expressions.
# Required wtree values are passed through the environment instead.
wtree: override MAKEOVERRIDES :=
ifneq ($(filter add remove start stop migrate-config,$(MF_DISPATCH_TARGET)),)
.PHONY: $(MF_DISPATCH_TARGET)
$(MF_DISPATCH_TARGET):
endif
endif
$(MF_DISPATCH_TARGET): SHELL := /usr/bin/true
# GNU Make 3.81 can run outer prerequisites before the old-file flag under
# -j. Only this outer make is serialized; recursive makes retain parallelism.
.NOTPARALLEL:
endif
endif
endif

ifndef MF_TOOLS_ROOT
$(error MF_TOOLS_ROOT is not set. Include modules/Makefile before using modules/wtree/Makefile.)
endif
ifndef mf_register_module
$(error wtree: Makefiles module registry is missing or invalid)
endif

MF_CURRENT_MODULE_ENTRY := $(lastword $(filter %/modules/wtree/Makefile,$(MAKEFILE_LIST)))
$(eval $(call mf_register_module,$(MF_CURRENT_MODULE_ENTRY),clean install help add remove status start stop migrate-config))

-include .makefiles/modules/wtree/prerequisites.mk
-include .makefiles/modules/wtree/targets.mk