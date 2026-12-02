#
# Filename: modules/wtree/targets.mk
# Last edited: 2026-12-02 12:23:04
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
.PHONY: add remove start stop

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
endif

status:: mf-wtree-ensure
	@case "$$WTREE_BIN" in */*) ;; *) WTREE_BIN="./$$WTREE_BIN" ;; esac; \
	"$$WTREE_BIN" status

clean::
	@echo '[wtree] clean skipped (active routes and proxy are unchanged)'

endif