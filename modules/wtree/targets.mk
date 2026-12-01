#
# Filename: modules/wtree/targets.mk
# Last edited: 2026-11-20
# Description: Public local worktree proxy targets.
#

ifndef MF_TOOLS_ROOT
$(error MF_TOOLS_ROOT is not set. Include modules/Makefile before using modules/wtree/targets.mk.)
endif

ifndef MF_WTREE_TARGETS_INCLUDED
MF_WTREE_TARGETS_INCLUDED := 1

.PHONY: help install clean up down status start stop routes machine

install:: mf-wtree-ensure
	@echo '[wtree] binary ready'

up::
	@if [ -z "$$WTREE_PORT" ]; then echo '[wtree] WTREE_PORT is required for up' >&2; exit 1; fi
	@$(MAKE) --no-print-directory -f .makefiles/modules/wtree/Makefile mf-wtree-ensure
	@case "$$WTREE_BIN" in */*) ;; *) WTREE_BIN="./$$WTREE_BIN" ;; esac; \
	if [ -n "$$WTREE_SLUG" ]; then \
		"$$WTREE_BIN" up --port "$$WTREE_PORT" --slug "$$WTREE_SLUG"; \
	else \
		"$$WTREE_BIN" up --port "$$WTREE_PORT"; \
	fi

down:: mf-wtree-ensure
	@case "$$WTREE_BIN" in */*) ;; *) WTREE_BIN="./$$WTREE_BIN" ;; esac; \
	if [ -n "$$WTREE_SLUG" ]; then \
		"$$WTREE_BIN" down --slug "$$WTREE_SLUG"; \
	else \
		"$$WTREE_BIN" down; \
	fi

status:: mf-wtree-ensure
	@case "$$WTREE_BIN" in */*) ;; *) WTREE_BIN="./$$WTREE_BIN" ;; esac; \
	"$$WTREE_BIN" status

start: up
ifeq ($(strip $(MF_SCOPED_MODULE)),wtree)
ifeq ($(strip $(MF_DISPATCH_TARGET)),start)
ifneq ($(strip $(MF_DISPATCH_ARG_1)),)
WTREE_PORT := $(MF_DISPATCH_ARG_1)
endif
ifneq ($(strip $(MF_DISPATCH_ARG_2)),)
WTREE_SLUG := $(MF_DISPATCH_ARG_2)
endif
endif
endif

stop: down
ifeq ($(strip $(MF_SCOPED_MODULE)),wtree)
ifeq ($(strip $(MF_DISPATCH_TARGET)),stop)
ifneq ($(strip $(MF_DISPATCH_ARG_1)),)
WTREE_SLUG := $(MF_DISPATCH_ARG_1)
endif
endif
endif

routes: status

machine:
	@case "$(MF_DISPATCH_ARG_1)" in \
		start|stop) ;; \
		*) echo '[wtree] machine action must be start or stop' >&2; exit 2 ;; \
	esac
	@$(MAKE) --no-print-directory -f .makefiles/modules/wtree/Makefile mf-wtree-ensure
	@case "$$WTREE_BIN" in */*) ;; *) WTREE_BIN="./$$WTREE_BIN" ;; esac; \
	"$$WTREE_BIN" machine $(MF_DISPATCH_ARG_1)

clean::
	@echo '[wtree] clean skipped (active routes and proxy are unchanged)'

endif