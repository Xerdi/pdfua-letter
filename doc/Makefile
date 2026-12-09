# The class manual, typeset from src/ua-letter.dtx.
#
#   make            build ua-letter.pdf
#   make clean
#
# It is built in src/ because that is where the .dtx addresses everything else
# from -- the conformance table with a relative path, and its own source with
# \DocInput -- and the result is moved here afterwards.

DOCDIR  := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))
PROJECT := $(abspath $(DOCDIR)/..)

# TEXMFHOME points at the project rather than at a personal texmf tree, so a
# ltxdoc.cfg or hyperref.cfg of your own cannot change the result: what fails
# here has to fail for everyone.
export TEXMFHOME := $(PROJECT)

# --norc bypasses a personal ~/.latexmkrc, whose custom dependencies can
# hard-fail a first-pass build; the project's own is then named explicitly,
# because it carries the index and change-log styles that doc.sty needs and
# that latexmk cannot guess.
LATEXMK := latexmk --norc -r $(PROJECT)/src/latexmkrc -lualatex \
             -interaction=nonstopmode -halt-on-error

.PHONY: all clean

all: ua-letter.pdf

# The conformance table is a prerequisite but not a requirement: the manual
# says so itself when it is missing, so a fresh clone builds without docker.
ua-letter.pdf: $(PROJECT)/src/ua-letter.dtx
	cd $(PROJECT)/src && $(LATEXMK) ua-letter.dtx
	mv $(PROJECT)/src/ua-letter.pdf $(DOCDIR)/

clean:
	cd $(PROJECT)/src && latexmk --norc -r $(PROJECT)/src/latexmkrc -C \
	    ua-letter.dtx >/dev/null 2>&1 || true
	rm -f $(PROJECT)/src/ua-letter.gls $(PROJECT)/src/ua-letter.glo
	rm -f $(DOCDIR)/ua-letter.pdf
