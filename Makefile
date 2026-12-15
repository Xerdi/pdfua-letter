# pdfua-letter -- a letter class that targets PDF/UA-2.
#
#   make generate    write tex/pdfua-letter.cls from src/pdfua-letter.dtx
#   make doc         build doc/pdfua-letter.pdf (the class manual)
#   make test        compile every example and run its check
#   make conformance validate the matrix with veraPDF (needs docker)
#   make package     a CTAN tarball
#   make docker-test test, conformance-check and doc in the test image (docker/)
#   make clean       remove build artefacts
#
# `test' is the target that has to pass before a change is claimed to work.
# It needs nothing beyond TeX Live and a python3: the structural checks drive
# show-pdf-tags, which TeX Live ships, and read its XML with the standard
# library. A check that needs something installed is a check that gets
# skipped, and the whole point of this class is that what it delivers is
# invisible in the output.

PROJECT   := pdfua-letter
PROJECT_ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
VERSION   := $(shell git describe --tags --always 2>/dev/null || echo v0.2.0)
TAR_BALL  := $(PROJECT)-$(VERSION).tar.gz

CLASS     := tex/$(PROJECT).cls
DTX       := src/$(PROJECT).dtx
INS       := src/$(PROJECT).ins

# The examples resolve the class through TEXINPUTS rather than through a
# personal texmf tree, so what fails here fails for everyone.
export TEXINPUTS := $(PROJECT_ROOT)/tex:$(TEXINPUTS)
export PYTHON    := python3

EXAMPLES := $(patsubst examples/%/,%,$(sort $(dir $(wildcard examples/*/*.tex))))

.PHONY: all generate doc test test-examples version-check conformance \
        conformance-check conformance-stale package clean \
        docker-image docker-test

all: generate

# Docstrip writes beside its source, which is the only place a paranoid
# openout_any lets it write, so the result is moved afterwards -- by name, so
# that nothing else in src/ can be swept along with it.
generate: $(CLASS)

$(CLASS): $(DTX) $(INS)
	@mkdir -p tex
	cd src && luatex --interaction=nonstopmode $(PROJECT).ins >/dev/null
	mv src/$(PROJECT).cls tex/

doc: generate
	$(MAKE) -C doc all

# Discovery is by directory, so adding an example needs no edit here. An
# example that brings a Makefile is asked for its `check' target instead of
# just being compiled: a PDF that compiles is not the same as a PDF that is
# correct, and for this class the difference is the entire subject.
test: generate version-check test-examples

# The manual states a version and the class states a version. Two places, so
# they are compared rather than trusted: a manual that documents 0.1.0 while
# shipping 0.2.0 is wrong in a way nothing else here would notice.
version-check:
	@driver="$$(sed -n 's/^.def.filedate{\(.*\)}$$/\1/p' $(DTX)) $$(sed -n 's/^.def.fileversion{\(.*\)}$$/\1/p' $(DTX))"; \
	 class=$$(sed -n 's/^ *\[\([0-9/]*\) v\([0-9][0-9.]*\) A letter class.*/\1 \2/p' $(DTX)); \
	 if [ "$$driver" = "$$class" ] && [ -n "$$class" ]; then \
	     echo "version-check: manual and class both say $$driver"; \
	 else \
	     echo "version-check: the manual says '$$driver', the class says '$$class'"; \
	     false; \
	 fi

test-examples:
	@fail=0; \
	for dir in $(EXAMPLES); do \
	    if [ -f examples/$$dir/Makefile ]; then \
	        $(MAKE) -C examples/$$dir check || fail=1; \
	    else \
	        echo "== $$dir (compile only)"; \
	        (cd examples/$$dir && lualatex --interaction=nonstopmode \
	            $$(basename $$(ls *.tex | head -1)) >/dev/null) || fail=1; \
	    fi; \
	done; \
	exit $$fail

# veraPDF says whether the claim holds. It needs docker and takes minutes, so
# it is not part of `test' and not run on CI; the table it writes is committed
# instead, because a conformance claim nobody can reproduce is worth nothing.
conformance: generate
	$(MAKE) -C test conformance

conformance-check: generate
	$(MAKE) -C test conformance-check

conformance-stale:
	$(MAKE) -C test conformance-stale

# The CTAN upload: the source, the manual, the README and the licence, flat in
# one directory, as CTAN's upload help lays it out for a package this size.
#
# Not the class: CTAN does not take files docstrip writes from a .dtx in the
# same upload ("must not be contained"), and TeX Live runs the .ins itself.
# Not the examples, the test suite, the docker image or any Makefile either:
# they are how this repository checks the class, not what a user installs, and
# the manual is the documentation.  Listing the five files by name, rather
# than excluding what should not go, means nothing new can slip in unasked.
# World-readable and not executable, as CTAN asks of files that are neither
# scripts nor directories.
CTAN_FILES := README.md LICENSE.txt $(DTX) $(INS) doc/$(PROJECT).pdf

$(TAR_BALL): doc
	tar --transform 's,^\(src\|doc\)/,,' --transform 's,^,$(PROJECT)/,' \
	    --owner=0 --group=0 --mode='u=rw,go=r' \
	    -czf $(TAR_BALL) $(CTAN_FILES)

# The test image: veraPDF with a minimal TeX Live, so the whole suite runs
# without a TeX Live on the machine and the conformance matrix runs without
# docker-in-docker.  The tag is a hash of docker/, so adding a package to
# docker/texlive.packages is all it takes to get a new image; an image that
# exists is not rebuilt.  DOCKER_TARGETS is what runs in it.
DOCKER_TAG     := $(shell cat docker/* | sha256sum | cut -c1-12)
DOCKER_IMAGE   ?= pdfua-letter-test:$(DOCKER_TAG)
DOCKER_TARGETS ?= test conformance-check doc
TL_REPOSITORY  ?= https://mirror.ctan.org/systems/texlive/tlnet

docker-image:
	@docker image inspect $(DOCKER_IMAGE) >/dev/null 2>&1 || \
	 docker build -t $(DOCKER_IMAGE) \
	     --build-arg VERAPDF_IMAGE=$$(sh test/conformance.sh --image) \
	     --build-arg TL_REPOSITORY=$(TL_REPOSITORY) docker

docker-test: docker-image
	docker run --rm --user "$$(id -u):$$(id -g)" \
	    -v "$(PROJECT_ROOT)":/work $(DOCKER_IMAGE) make $(DOCKER_TARGETS)

package: $(TAR_BALL)
	@echo "Created $(TAR_BALL)"

clean:
	rm -f src/*.log src/*.aux
	rm -f examples/*/*.aux examples/*/*.log examples/*/*.out examples/*/*.pdf
	$(MAKE) -C doc clean
	rm -rf test/out test/*.build.log
	rm -f $(TAR_BALL)
