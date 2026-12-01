#
# Filename: modules/core/dispatch.mk
# Description: Scoped module dispatch with optional positional arguments.
#
# Command-line forms:
#   make <target>
#   make <module> <target> [arg...]

ifneq ($(MF_LEGACY_GOALS),1)
ifneq ($(words $(MAKECMDGOALS)),0)
ifneq ($(filter 1,$(words $(MAKECMDGOALS))),1)
MF_DISPATCH_MODULE := $(word 1,$(MAKECMDGOALS))
MF_DISPATCH_TARGET := $(word 2,$(MAKECMDGOALS))
MF_DISPATCH_ARGS := $(wordlist 3,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
MF_DISPATCH_ARG_1 := $(word 1,$(MF_DISPATCH_ARGS))
MF_DISPATCH_ARG_2 := $(word 2,$(MF_DISPATCH_ARGS))
MF_DISPATCH_ARG_3 := $(word 3,$(MF_DISPATCH_ARGS))
MF_DISPATCH_ARG_4 := $(word 4,$(MF_DISPATCH_ARGS))

ifneq ($(strip $(wildcard .makefiles/modules/$(MF_DISPATCH_MODULE)/Makefile)),)
MAKEFLAGS += -o $(MF_DISPATCH_TARGET)
$(foreach arg,$(MF_DISPATCH_ARGS),$(eval MAKEFLAGS += -o $(arg)))
$(foreach arg,$(MF_DISPATCH_ARGS),$(eval $(arg): SHELL := $(shell if [ -x /usr/bin/true ]; then printf /usr/bin/true; elif [ -x /bin/true ]; then printf /bin/true; fi)))
.PHONY: $(MF_DISPATCH_MODULE) $(MF_DISPATCH_ARGS)
$(MF_DISPATCH_TARGET): SHELL := $(shell if [ -x /usr/bin/true ]; then printf /usr/bin/true; elif [ -x /bin/true ]; then printf /bin/true; fi)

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
			$(MAKE) --no-print-directory "$(MF_DISPATCH_SETUP)" || exit $$?; \
		fi; \
		$(MAKE) --no-print-directory mf-verify-module MF_VERIFY_MODULE="$(MF_DISPATCH_MODULE)" || exit $$?; \
		$(MAKE) MF_SCOPED_MODULE="$(MF_DISPATCH_MODULE)" MF_DISPATCH_TARGET="$(MF_DISPATCH_TARGET)" MF_DISPATCH_ARG_1="$(MF_DISPATCH_ARG_1)" MF_DISPATCH_ARG_2="$(MF_DISPATCH_ARG_2)" MF_DISPATCH_ARG_3="$(MF_DISPATCH_ARG_3)" MF_DISPATCH_ARG_4="$(MF_DISPATCH_ARG_4)" -f "$(MF_MODULE_ENTRY_$(MF_DISPATCH_MODULE))" "$(MF_DISPATCH_TARGET)"; \
	fi
endif
endif
endif
endif
