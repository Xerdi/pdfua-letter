# Shared rules for the examples.
#
# Every example resolves the class through TEXINPUTS, and TEXMFHOME is pointed
# at the project rather than at a personal texmf tree, so what fails here fails
# for everyone: a pdfua-letter.cfg or a hyperref.cfg of your own cannot change the
# result.
#
# Two passes, always. tagpdf writes the structure tree through the .aux, and
# lastpage writes the page count the same way, so a single pass leaves both a
# run behind -- and the letter that comes out of it is wrong in exactly the way
# nothing on the page shows.

EXAMPLES_DIR := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))
PROJECT_ROOT := $(abspath $(EXAMPLES_DIR)/..)

# The examples directory is on TEXINPUTS as well, so the shared assertion
# helpers are one \input away from any example without being copied into it.
export TEXINPUTS := $(PROJECT_ROOT)/tex:$(EXAMPLES_DIR):$(TEXINPUTS)
export TEXMFHOME := $(PROJECT_ROOT)

# No virtualenv and no PDF library. ua-check drives show-pdf-tags, which ships
# with TeX Live, and reads its XML with the Python standard library.
PYTHON   ?= python3
UACHECK  := $(PYTHON) $(PROJECT_ROOT)/test/ua-check
SHOWTAGS := show-pdf-tags

LUALATEX := lualatex --interaction=nonstopmode

# WATCH=1 turns the build into a watch: `make WATCH=1' rebuilds on every save
# and refreshes the viewer, which is how a layout gets tuned against a proof
# sheet -- change a length, save, look -- instead of one make cycle per guess.
#
# WATCH_DOC names the document, since a directory can hold several; it defaults
# to the first. VIEW=none watches without opening a viewer.
#
# Why it needs its own latexmkrc rather than a bare --pvc: see examples/latexmkrc.
WATCH_DOC ?= $(firstword $(basename $(wildcard *.tex)))
VIEW      ?=
LATEXMK   := latexmk --norc -r $(EXAMPLES_DIR)/latexmkrc -lualatex \
               -interaction=nonstopmode

# The class is a prerequisite of every example, and it is also buildable from
# here. Naming it without a rule to make it was worse than not naming it: an
# example run on its own then used whatever .cls happened to be on disk, so an
# edit to the source could be tested against the version before it and pass.
# That is the same failure the class itself is about -- a generated file is
# only wrong once it is rebuilt.
CLASS := $(PROJECT_ROOT)/tex/pdfua-letter.cls

$(CLASS): $(PROJECT_ROOT)/src/pdfua-letter.dtx $(PROJECT_ROOT)/src/pdfua-letter.ins
	$(MAKE) -C $(PROJECT_ROOT) generate

.PHONY: all check report clean watch
.DEFAULT_GOAL := all
ifeq ($(WATCH),1)
.DEFAULT_GOAL := watch
endif

watch: $(CLASS)
	UA_PROJECT=$(PROJECT_ROOT) $(LATEXMK) -pvc \
	    $(if $(VIEW),-view=$(VIEW),) $(WATCH_DOC).tex

%.pdf: %.tex $(CLASS)
	@$(LUALATEX) $< >/dev/null || { \
	    echo "--- $* failed ---"; \
	    grep -A3 '^!' $*.log | head -40; \
	    false; \
	}
	@$(LUALATEX) $< >/dev/null

# EXTRA_CLEAN lets an example add what it generates without redefining the
# rule, which make would warn about and then quietly honour only once.
clean:
	rm -f *.pdf *.aux *.log *.out *.toc *.fls *.fdb_latexmk $(EXTRA_CLEAN)
