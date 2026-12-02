#
# Filename: modules/wtree/targets.mk
# Last edited: 2026-12-02 18:45:58
# Description: Public local worktree proxy targets.
#

ifndef MF_TOOLS_ROOT
$(error MF_TOOLS_ROOT is not set. Include modules/Makefile before using modules/wtree/targets.mk.)
endif

ifndef MF_WTREE_TARGETS_INCLUDED
MF_WTREE_TARGETS_INCLUDED := 1

.PHONY: help install clean status

install:: mf-wtree-ensure
	@echo '[wtree] binary ready'

ifeq ($(strip $(MF_SCOPED_MODULE)),wtree)
.PHONY: add remove start stop migrate-config

add:
	@if [ "$$MF_WTREE_ARG_COUNT" -gt 0 ]; then port=$$MF_DISPATCH_ARG_1; else port=$$WTREE_PORT; fi; \
	if [ -z "$$port" ]; then echo '[wtree] port or WTREE_PORT is required for add' >&2; exit 1; fi
	@$(MAKE) --no-print-directory -f .makefiles/modules/wtree/Makefile mf-wtree-ensure
	@case "$$WTREE_BIN" in */*) ;; *) WTREE_BIN="./$$WTREE_BIN" ;; esac; \
	if [ "$$MF_WTREE_ARG_COUNT" -gt 0 ]; then port=$$MF_DISPATCH_ARG_1; else port=$$WTREE_PORT; fi; \
	if [ "$$MF_WTREE_ARG_COUNT" -gt 1 ]; then slug=$$MF_DISPATCH_ARG_2; else slug=$$WTREE_SLUG; fi; \
	if [ -n "$$slug" ]; then \
		"$$WTREE_BIN" add "$$port" "$$slug"; \
	else \
		"$$WTREE_BIN" add "$$port"; \
	fi

remove: mf-wtree-ensure
	@case "$$WTREE_BIN" in */*) ;; *) WTREE_BIN="./$$WTREE_BIN" ;; esac; \
	if [ "$$MF_WTREE_ARG_COUNT" -gt 0 ]; then slug=$$MF_DISPATCH_ARG_1; else slug=$$WTREE_SLUG; fi; \
	if [ -n "$$slug" ]; then \
		"$$WTREE_BIN" remove "$$slug"; \
	else \
		"$$WTREE_BIN" remove; \
	fi

start stop: mf-wtree-ensure
	@case "$$WTREE_BIN" in */*) ;; *) WTREE_BIN="./$$WTREE_BIN" ;; esac; \
	"$$WTREE_BIN" "$$MF_DISPATCH_TARGET"

# Migration is an explicit offline operation: never bootstrap a binary here.
migrate-config:
	@if [ "$$(uname -s)" != Darwin ]; then echo '[wtree] migrate-config is only available on macOS' >&2; exit 1; fi; \
	dest=$$WTREE_BIN; \
	if [ -z "$$dest" ]; then echo '[wtree] migrate-config requires an existing executable WTREE_BIN' >&2; exit 1; fi; \
	case "$$dest" in /*) ;; *) dest="./$$dest" ;; esac; \
	if [ -L "$$dest" ] || [ ! -f "$$dest" ] || [ ! -x "$$dest" ]; then \
		echo '[wtree] migrate-config requires an existing non-symlink executable WTREE_BIN (no download)' >&2; exit 1; \
	fi; \
	"$$dest" migrate-config
endif

status:: mf-wtree-ensure
	@case "$$WTREE_BIN" in */*) ;; *) WTREE_BIN="./$$WTREE_BIN" ;; esac; \
	"$$WTREE_BIN" status

clean::
	@echo '[wtree] clean skipped (active routes and proxy are unchanged)'

endif