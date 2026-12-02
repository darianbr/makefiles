#
# Filename: modules/core/dispatch.mk
# Last edited: 2026-12-02 12:23:19
# Description: Scoped module and positional argument dispatch.
#
# Exact forms:
#   make <target>
#   make <module> <target> [arg...]
# Positional args are made available as MF_DISPATCH_ARG_1, etc.

ifneq ($(MF_LEGACY_GOALS),1)
ifneq ($(words $(MAKECMDGOALS)),0)
ifneq ($(filter 1,$(words $(MAKECMDGOALS))),1)
MF_DISPATCH_MODULE := $(word 1,$(MAKECMDGOALS))
MF_DISPATCH_TARGET := $(word 2,$(MAKECMDGOALS))
MF_DISPATCH_ARGS := $(wordlist 3,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
mf_dispatch_chars := a b c d e f g h i j k l m n o p q r s t u v w x y z A B C D E F G H I J K L M N O P Q R S T U V W X Y Z 0 1 2 3 4 5 6 7 8 9 - _ . / : +
mf_dispatch_strip = $(if $(1),$(call mf_dispatch_strip,$(wordlist 2,$(words $(1)),$(1)),$(subst $(firstword $(1)),,$(2))),$(2))
MF_DISPATCH_SETUP_OVERRIDES := $(strip $(foreach var,$(.VARIABLES),$(if $(filter command line,$(origin $(var))),$(if $(filter WTREE_%,$(var)),,$(if $(strip $(call mf_dispatch_strip,$(mf_dispatch_chars),$(value $(var)))),,$(var)='$(value $(var))')))))
MF_DISPATCH_ARG_1 := $(word 1,$(MF_DISPATCH_ARGS))
MF_DISPATCH_ARG_2 := $(word 2,$(MF_DISPATCH_ARGS))
MF_DISPATCH_ARG_3 := $(word 3,$(MF_DISPATCH_ARGS))
MF_DISPATCH_ARG_4 := $(word 4,$(MF_DISPATCH_ARGS))
ifneq ($(strip $(wildcard .makefiles/modules/$(MF_DISPATCH_MODULE)/Makefile)),)
# GNU Make flattens goal arguments into whitespace-separated words and its
# eval/MAKEFLAGS handling cannot safely represent arbitrary goal characters.
# Reject unsafe wtree positional tokens before either is evaluated. Arbitrary
# values can instead be supplied via the exported WTREE_PORT/WTREE_SLUG.
ifeq ($(MF_DISPATCH_MODULE),wtree)
mf_wtree_chars := a b c d e f g h i j k l m n o p q r s t u v w x y z A B C D E F G H I J K L M N O P Q R S T U V W X Y Z 0 1 2 3 4 5 6 7 8 9 - _ .
mf_wtree_strip = $(if $(1),$(call mf_wtree_strip,$(wordlist 2,$(words $(1)),$(1)),$(subst $(firstword $(1)),,$(2))),$(2))
ifneq ($(strip $(call mf_wtree_strip,$(mf_wtree_chars),$(MF_DISPATCH_TARGET) $(MF_DISPATCH_ARGS))),)
$(error wtree: target and positional arguments must use only letters, digits, dot, underscore or hyphen; use WTREE_PORT/WTREE_SLUG for other values)
endif
MF_WTREE_ARG_COUNT := $(words $(MF_DISPATCH_ARGS))
ifeq ($(MF_DISPATCH_TARGET),add)
ifneq ($(filter $(MF_WTREE_ARG_COUNT),0 1 2),$(MF_WTREE_ARG_COUNT))
$(error wtree: add accepts a port and optional slug)
endif
else ifeq ($(MF_DISPATCH_TARGET),remove)
ifneq ($(filter $(MF_WTREE_ARG_COUNT),0 1),$(MF_WTREE_ARG_COUNT))
$(error wtree: remove accepts at most one slug)
endif
else
ifneq ($(MF_WTREE_ARG_COUNT),0)
$(error wtree: $(MF_DISPATCH_TARGET) does not accept positional arguments)
endif
endif
export MF_DISPATCH_ARG_1 MF_DISPATCH_ARG_2 MF_WTREE_ARG_COUNT
endif
MAKEFLAGS += -o $(MF_DISPATCH_TARGET)
$(foreach arg,$(MF_DISPATCH_ARGS),$(eval MAKEFLAGS += -o $(arg)))
$(foreach arg,$(MF_DISPATCH_ARGS),$(eval $(arg): SHELL := /bin/true))
.PHONY: $(MF_DISPATCH_MODULE) $(MF_DISPATCH_ARGS)
$(MF_DISPATCH_TARGET): SHELL := /bin/true
$(MF_DISPATCH_MODULE)::
	@if [ -z "$(filter $(MF_DISPATCH_MODULE),$(MF_MODULES))" ]; then \
		printf '%s\n' "makefiles: unknown module '$(MF_DISPATCH_MODULE)'; imported modules: $(or $(sort $(MF_MODULES)),(none))" >&2; \
		printf '%s\n' 'makefiles: usage: make <target> | make <module> <target> [arg...]' >&2; \
		exit 2; \
	elif [ -z "$(filter $(MF_DISPATCH_TARGET),$(MF_MODULE_TARGETS_$(MF_DISPATCH_MODULE)))" ]; then \
		printf '%s\n' "makefiles: target '$(MF_DISPATCH_TARGET)' is not available in module '$(MF_DISPATCH_MODULE)'; available targets: $(or $(sort $(MF_MODULE_TARGETS_$(MF_DISPATCH_MODULE))),(none))" >&2; \
		exit 2; \
	else \
		if [ -n "$(MF_DISPATCH_SETUP)" ] && [ -n "$(filter $(MF_DISPATCH_MODULE):$(MF_DISPATCH_TARGET),$(MF_DISPATCH_SETUP_PAIRS))" ]; then \
			$(MAKE) --no-print-directory $(MF_DISPATCH_SETUP_OVERRIDES) "$(MF_DISPATCH_SETUP)" || exit $$?; \
		fi; \
		$(MAKE) MF_SCOPED_MODULE="$(MF_DISPATCH_MODULE)" MF_DISPATCH_TARGET="$(MF_DISPATCH_TARGET)" $(if $(filter wtree,$(MF_DISPATCH_MODULE)),,MF_DISPATCH_ARG_1="$(MF_DISPATCH_ARG_1)" MF_DISPATCH_ARG_2="$(MF_DISPATCH_ARG_2)" MF_DISPATCH_ARG_3="$(MF_DISPATCH_ARG_3)" MF_DISPATCH_ARG_4="$(MF_DISPATCH_ARG_4)") -f "$(MF_MODULE_ENTRY_$(MF_DISPATCH_MODULE))" "$(MF_DISPATCH_TARGET)"; \
	fi
endif
endif
endif
endif
