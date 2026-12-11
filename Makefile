PROJECT_NAME := occurrence
NVIM_VERSION := 0.10.0
# Keep in sync with the version in .github/actions/docs-check/action.yml.
PANVIMDOC_VERSION := v6.2.0
PANVIMDOC := ./vendor/panvimdoc-$(PANVIMDOC_VERSION)/panvimdoc.sh
LUA_PATH := './lua_modules/share/lua/5.1/?.lua;./lua_modules/share/lua/5.1/?/init.lua;;'
LUA_CPATH := './lua_modules/lib/lua/5.1/?.so;;'

./lua_modules/bin/%:
	@mkdir -p $(@D)
	@mkdir -p .luarocks
	@luarocks config --scope project lua_version 5.1
	@luarocks install $*

$(PANVIMDOC):
	@mkdir -p $(@D)
	@git -c advice.detachedHead=false clone --depth 1 --branch $(PANVIMDOC_VERSION) https://github.com/kdheepak/panvimdoc.git $(@D)

./doc/%.txt: $(PANVIMDOC) README.md Makefile
	@mkdir -p $(@D)
	@$< --project-name "$*" --input-file "$(word 2,$^)" --vim-version "NVIM >= $(NVIM_VERSION)"

./doc/tags: README.md Makefile
	@mkdir -p $(@D)
	@printf "%s\n" "Generating help tags in $(@D)"
	@printf "%s\n" "nvim --headless -c 'helptags $(@D)' -c q"
	@nvim --headless -c "helptags $(@D)" -c q

.PHONY: doc
doc: ./doc/$(PROJECT_NAME).txt ./doc/tags

# Allow passing arguments after target name
%:
	@:

.PHONY: test
test: ./lua_modules/bin/busted ./lua_modules/bin/nlua
	@LUA_PATH=$(LUA_PATH) LUA_CPATH=$(LUA_CPATH) $< --lua $(word 2,$^) --exclude-pattern=perf_* $(or $(filter-out $@,$(MAKECMDGOALS)),tests/)

.PHONY: test-perf
test-perf: ./lua_modules/bin/busted ./lua_modules/bin/nlua
	@LUA_PATH=$(LUA_PATH) LUA_CPATH=$(LUA_CPATH) $< --lua $(word 2,$^) $(or $(filter-out $@,$(MAKECMDGOALS)),tests/perf_*)

.PHONY: install-hooks
install-hooks:
	@./git-hooks/install.sh
