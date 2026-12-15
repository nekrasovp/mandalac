CC ?= cc
CFLAGS ?= -O2 -std=c11 -Wall -Wextra -Wpedantic
LDLIBS ?= -lm
VERSION ?= dev
PLATFORM ?= local
DIST_DIR ?= dist
PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
OMARCHY_PLUGIN_VALIDATE ?= omarchy plugin validate
DOCKER ?= docker
DOCKER_CONTEXT ?=
DOCKER_CONTEXT_ARG := $(if $(DOCKER_CONTEXT),--context $(DOCKER_CONTEXT))
OMARCHY_DOCKER_IMAGE ?= mandalac-omarchy-compat:local

.PHONY: all check clean dist install preview preview-omz test test-omarchy test-omarchy-docker test-omz

all: mandala

mandala: mandala.c
	$(CC) $(CPPFLAGS) $(CFLAGS) mandala.c $(LDFLAGS) $(LDLIBS) -o $@

install: mandala
	mkdir -p "$(DESTDIR)$(BINDIR)"
	install -m 755 mandala "$(DESTDIR)$(BINDIR)/mandala"

check: mandala
	./mandala --check

test: check
	python3 tests/test_shellsaver.py ./mandala
	PYTHONDONTWRITEBYTECODE=1 python3 tests/test_omarchy_bridge.py ./mandala
	python3 tests/test_package_release.py

test-omarchy: mandala
	PYTHONDONTWRITEBYTECODE=1 python3 tests/test_omarchy_bridge.py ./mandala
	$(OMARCHY_PLUGIN_VALIDATE) .

test-omarchy-docker:
	$(DOCKER) $(DOCKER_CONTEXT_ARG) build \
		--file contrib/omarchy/Dockerfile \
		--tag $(OMARCHY_DOCKER_IMAGE) .
	$(DOCKER) $(DOCKER_CONTEXT_ARG) run --rm \
		--init \
		--network none \
		--read-only \
		--tmpfs /tmp:rw,nosuid,nodev,size=64m \
		--cap-drop ALL \
		--security-opt no-new-privileges \
		$(OMARCHY_DOCKER_IMAGE)

test-omz: mandala
	zsh -n contrib/oh-my-zsh/mandala.zsh tests/test_omz_mandala.zsh
	zsh tests/test_omz_mandala.zsh

preview: mandala
	python3 tools/generate_readme_gif.py ./mandala assets/mandala.gif

preview-omz: mandala
	MANDALAC_BIN="$(CURDIR)/mandala" python3 tools/generate_readme_gif.py \
		/usr/bin/zsh assets/omz-mandala.gif \
		--argument=contrib/oh-my-zsh/mandala.zsh --seconds=6

dist: mandala
	python3 tools/package_release.py \
		--binary ./mandala \
		--version "$(VERSION)" \
		--platform "$(PLATFORM)" \
		--output-dir "$(DIST_DIR)"

clean:
	rm -f mandala
